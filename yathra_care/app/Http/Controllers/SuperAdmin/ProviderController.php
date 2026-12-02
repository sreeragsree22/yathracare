<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\Provider;
use App\Models\ProviderBusinessAssignment;
use Illuminate\Http\Request;

class ProviderController extends Controller
{
    public const SUPPORTED_BUSINESS_TYPES = [
        'workshop' => 'Workshop',
        'fuel' => 'Fuel',
        'taxi_service' => 'Taxi Service',
        'doorstep_service' => 'Doorstep Service',
        'towing' => 'Towing',
        'service_station' => 'Service Station',
        'ev_charging' => 'EV Charging',
        'vehicle_detailing' => 'Vehicle Detailing',
        'pollution_check' => 'Pollution Check',
        'market_place' => 'Market Place',
        'vehicle_scrap' => 'Vehicle Scrap',
        'ambulance' => 'Ambulance',
        'rental' => 'Rental',
        'tyre_repair' => 'Tyre Repair',
        'vehicle_care' => 'Vehicle Care',
        'parking' => 'Parking',
        'accessories' => 'Accessories',
        'driver' => 'Driver',
        'mechanic' => 'Mechanic',
    ];

    public function index(Request $request)
    {
        $query = Provider::with(['user', 'businessAssignments', 'ratings'])
            ->orderBy('created_at', 'desc');

        // Search by business name, owner name, email, or contact number
        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('business_name', 'like', "%{$search}%")
                  ->orWhere('owner_name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('id', $search);
            });
        }

        // Filter by Approval Status
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        // Filter by Business Type
        if ($request->filled('business_type')) {
            $businessType = $request->business_type;
            $normalizedType = str_replace('-', '_', $businessType);
            $query->where(function ($q) use ($normalizedType, $businessType) {
                $q->whereHas('businessAssignments', function ($aq) use ($normalizedType, $businessType) {
                    $aq->where('business_type_slug', $normalizedType)
                       ->orWhere('business_type_slug', $businessType);
                })->orWhereJsonContains('business_types', $normalizedType)
                  ->orWhereJsonContains('business_types', $businessType);
            });
        }

        $providers = $query->paginate(15)->withQueryString();
        $supportedBusinessTypes = self::SUPPORTED_BUSINESS_TYPES;

        return view('superadmin.provider.index', compact('providers', 'supportedBusinessTypes'));
    }

    public function pending(Request $request)
    {
        $request->merge(['status' => 'UNDER_REVIEW']);
        return $this->index($request);
    }

    public function show($id)
    {
        $provider = Provider::with([
            'user',
            'locations',
            'providerServices.service.category',
            'documents',
            'businessAssignments',
            'ratings' => function ($q) {
                $q->orderBy('created_at', 'desc');
            }
        ])->findOrFail($id);

        $supportedBusinessTypes = self::SUPPORTED_BUSINESS_TYPES;

        // Load driver/mechanic profile if linked via user account
        $driverProfile = $provider->user ? \App\Models\Driver::where('user_id', $provider->user->id)->first() : null;
        $mechanicProfile = $provider->user ? \App\Models\Mechanic::where('user_id', $provider->user->id)->first() : null;

        return view('superadmin.provider.show', compact('provider', 'supportedBusinessTypes', 'driverProfile', 'mechanicProfile'));
    }

    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:APPROVED,REJECTED,UNDER_REVIEW,SUSPENDED',
            'rejection_reason' => 'nullable|string|max:1000'
        ]);

        $provider = Provider::findOrFail($id);
        $provider->status = $request->status;
        $provider->rejection_reason = $request->status === 'REJECTED' ? $request->rejection_reason : null;
        $provider->save();

        // Also sync status with associated Driver or Mechanic record if applicable
        if ($provider->user) {
            \App\Models\Driver::where('user_id', $provider->user->id)->update([
                'status' => $request->status,
                'rejection_reason' => $provider->rejection_reason,
            ]);
            \App\Models\Mechanic::where('user_id', $provider->user->id)->update([
                'status' => $request->status,
                'rejection_reason' => $provider->rejection_reason,
            ]);
        }

        return back()->with('success', 'Provider status updated successfully.');
    }

    public function assignBusinessTypes(Request $request, $id)
    {
        $request->validate([
            'business_types' => 'nullable|array',
            'business_types.*' => 'string'
        ]);

        $provider = Provider::findOrFail($id);
        $selectedTypes = $request->input('business_types', []);

        // Validate each type is in supported list
        $validKeys = array_keys(self::SUPPORTED_BUSINESS_TYPES);
        $cleanedTypes = [];
        foreach ($selectedTypes as $type) {
            $normalized = str_replace('-', '_', $type);
            if (in_array($normalized, $validKeys)) {
                $cleanedTypes[] = $normalized;
            }
        }
        $cleanedTypes = array_unique($cleanedTypes);

        \Illuminate\Support\Facades\DB::transaction(function () use ($provider, $cleanedTypes, $request) {
            // Delete existing assignments not in selected
            $provider->businessAssignments()->whereNotIn('business_type_slug', $cleanedTypes)->delete();

            // Insert new ones
            $currentSlugs = $provider->businessAssignments()->pluck('business_type_slug')->toArray();
            $adminIdentifier = auth()->user() ? auth()->user()->email ?? (string)auth()->id() : 'SuperAdmin';

            foreach ($cleanedTypes as $slug) {
                if (!in_array($slug, $currentSlugs)) {
                    ProviderBusinessAssignment::create([
                        'provider_id' => $provider->id,
                        'business_type_slug' => $slug,
                        'assigned_by' => $adminIdentifier,
                    ]);
                }
            }

            // Sync with provider's business_types json column for backwards-compatibility
            $provider->business_types = $cleanedTypes;
            $provider->save();
        });

        return back()->with('success', 'Business types assigned successfully.');
    }


    public function store(Request $request)
    {
        $request->validate([
            'mobile' => ['required', 'regex:/^[0-9]{10}$/'],
            'owner_name' => 'nullable|string|max:255',
            'business_name' => 'nullable|string|max:255',
            'email' => 'nullable|email|max:255',
            'business_types' => 'nullable|array',
            'business_types.*' => 'string',
            'status' => 'nullable|in:DRAFT,UNDER_REVIEW,APPROVED,SUSPENDED',
            'address' => 'nullable|string|max:500',
        ]);

        $mobile = $request->mobile;
        $providerUserEmail = $mobile . '@provider.yathracare.com';

        $provider = \Illuminate\Support\Facades\DB::transaction(function () use ($request, $mobile, $providerUserEmail) {
            // 1. Find or create User mapped to this mobile number
            $user = \App\Models\User::firstOrCreate(
                ['email' => $providerUserEmail],
                [
                    'name' => $request->owner_name ?: ('Provider ' . $mobile),
                    'password' => \Illuminate\Support\Facades\Hash::make(uniqid('prov_pwd_', true)),
                    'is_superadmin' => 0,
                ]
            );

            if ($request->filled('owner_name') && $user->name === 'Provider User') {
                $user->name = $request->owner_name;
                $user->save();
            }

            // 2. Find or create Provider record
            $provider = Provider::firstOrNew(['user_id' => $user->id]);
            $isNew = !$provider->exists;

            if ($isNew || $request->filled('business_name')) {
                $provider->business_name = $request->business_name ?: ($provider->business_name ?: ('Business ' . $mobile));
            }
            if ($isNew || $request->filled('owner_name')) {
                $provider->owner_name = $request->owner_name ?: ($provider->owner_name ?: 'Pending');
            }
            if ($request->filled('email')) {
                $provider->email = $request->email;
            }

            // Sync contact numbers
            $existingContacts = is_array($provider->contact_numbers) ? $provider->contact_numbers : [];
            if (!in_array($mobile, $existingContacts)) {
                $existingContacts[] = $mobile;
            }
            $provider->contact_numbers = array_values(array_unique($existingContacts));

            if ($isNew || $request->filled('status')) {
                $provider->status = $request->status ?: ($provider->status ?: 'UNDER_REVIEW');
            }

            // 3. Process business types if selected
            $validKeys = array_keys(self::SUPPORTED_BUSINESS_TYPES);
            $selectedTypes = $request->input('business_types', []);
            $cleanedTypes = [];
            foreach ($selectedTypes as $type) {
                $normalized = str_replace('-', '_', $type);
                if (in_array($normalized, $validKeys)) {
                    $cleanedTypes[] = $normalized;
                }
            }
            $cleanedTypes = array_values(array_unique($cleanedTypes));

            if (!empty($cleanedTypes)) {
                $provider->business_types = $cleanedTypes;
            }

            $provider->save();

            // 4. Sync ProviderBusinessAssignment records
            if (!empty($cleanedTypes)) {
                $adminIdentifier = auth()->user() ? auth()->user()->email ?? (string)auth()->id() : 'SuperAdmin';
                foreach ($cleanedTypes as $slug) {
                    ProviderBusinessAssignment::firstOrCreate(
                        [
                            'provider_id' => $provider->id,
                            'business_type_slug' => $slug,
                        ],
                        [
                            'assigned_by' => $adminIdentifier,
                        ]
                    );
                }
            }

            // 5. Initial primary location if address provided
            if ($request->filled('address')) {
                \App\Models\ProviderLocation::firstOrCreate(
                    [
                        'provider_id' => $provider->id,
                        'is_primary' => true,
                    ],
                    [
                        'branch_id' => 'branch_' . time() . '_' . rand(100, 999),
                        'name' => $request->business_name ? ($request->business_name . ' Main Branch') : 'Main Branch',
                        'address' => $request->address,
                        'contact_number' => $mobile,
                        'working_days' => 'Mon-Sun',
                        'working_hours' => '09:00 AM - 09:00 PM',
                        'enabled_service_category_ids' => $cleanedTypes,
                    ]
                );
            }

            return $provider;
        });

        return redirect()->route('provider.index')->with('success', 'Provider account created and configured successfully for mobile ' . $mobile . '.');
    }

    /**
     * Safely stream uploaded verification documents and provider photos to SuperAdmin
     */
    public function serveMedia(Request $request)
    {
        $path = $request->query('path');
        if (empty($path) || !is_string($path)) {
            abort(404, 'File not specified');
        }

        // Clean path to prevent directory traversal
        $cleanPath = ltrim(str_replace(['../', '..\\'], '', $path), '/\\');
        if (str_starts_with($cleanPath, 'storage/app/public/')) {
            $cleanPath = substr($cleanPath, 19);
        } elseif (str_starts_with($cleanPath, 'storage/')) {
            $cleanPath = substr($cleanPath, 8);
        }

        // Candidates to search on disk
        $candidates = [
            storage_path('app/public/' . $cleanPath),
            storage_path('app/' . $cleanPath),
            public_path('storage/' . $cleanPath),
            public_path($cleanPath),
            storage_path('framework/testing/disks/public/' . $cleanPath),
        ];

        $matchedFile = null;
        foreach ($candidates as $cand) {
            if (file_exists($cand) && is_file($cand)) {
                $matchedFile = $cand;
                break;
            }
        }

        // If exact hash not found (e.g. simulated/mock upload path from test or external device), check by filename
        if (!$matchedFile) {
            $fileName = basename($cleanPath);
            $dirCandidates = [
                storage_path('app/public/provider_documents'),
                storage_path('app/public/provider_photos/main'),
                storage_path('app/public/provider_photos/work'),
                storage_path('app/provider_documents'),
                storage_path('app/provider_photos'),
            ];
            foreach ($dirCandidates as $d) {
                if (is_dir($d) && file_exists($d . DIRECTORY_SEPARATOR . $fileName)) {
                    $matchedFile = $d . DIRECTORY_SEPARATOR . $fileName;
                    break;
                }
            }
        }

        if (!$matchedFile) {
            $ext = strtolower(pathinfo($cleanPath, PATHINFO_EXTENSION));
            if (in_array($ext, ['jpg', 'jpeg', 'png', 'webp', 'gif'])) {
                // Return SVG placeholder for missing images
                $svg = '<svg xmlns="http://www.w3.org/2000/svg" width="300" height="200" viewBox="0 0 300 200"><rect fill="#f8fafc" width="300" height="200" stroke="#cbd5e1"/><text fill="#64748b" font-family="sans-serif" font-size="14" font-weight="bold" x="50%" y="50%" text-anchor="middle">Image Not On Server</text><text fill="#94a3b8" font-family="sans-serif" font-size="11" x="50%" y="65%" text-anchor="middle">'.htmlspecialchars(basename($cleanPath)).'</text></svg>';
                return response($svg, 200, ['Content-Type' => 'image/svg+xml']);
            }
            abort(404, 'Requested document or image file does not exist on server.');
        }

        return response()->file($matchedFile);
    }
}
