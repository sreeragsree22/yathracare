<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\Provider;
use App\Models\ProviderBusinessAssignment;
use App\Models\ProviderRating;
use App\Models\Driver;
use App\Models\Mechanic;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function dashboard()
    {
        // 1. Total providers
        $totalProviders = Provider::count();

        // 2. Approvals breakdown
        $pendingApprovals = Provider::where('status', 'UNDER_REVIEW')->count();
        $approvedProviders = Provider::where('status', 'APPROVED')->count();
        $rejectedProviders = Provider::where('status', 'REJECTED')->count();
        $suspendedProviders = Provider::where('status', 'SUSPENDED')->count();
        $draftProviders = Provider::where('status', 'DRAFT')->count();

        // 3. Drivers & Mechanics
        $totalDrivers = Driver::count();
        $totalMechanics = Mechanic::count();

        // 4. Customer Rating stats
        $averageCustomerRating = ProviderRating::avg('rating');
        $averageCustomerRating = $averageCustomerRating ? round($averageCustomerRating, 1) : null;
        $totalReviews = ProviderRating::count();

        // 5. Providers grouped by business type
        // Gather from provider_business_assignments and fallback to providers.business_types json
        $assignedStats = ProviderBusinessAssignment::select('business_type_slug', DB::raw('count(*) as count'))
            ->groupBy('business_type_slug')
            ->pluck('count', 'business_type_slug')
            ->toArray();

        $supportedTypes = ProviderController::SUPPORTED_BUSINESS_TYPES;
        $providersByBusinessType = [];
        foreach ($supportedTypes as $slug => $title) {
            $count = $assignedStats[$slug] ?? 0;
            // Also check json column
            $jsonCount = Provider::whereJsonContains('business_types', $slug)
                ->orWhereJsonContains('business_types', str_replace('_', '-', $slug))
                ->count();
            $providersByBusinessType[$title] = max($count, $jsonCount);
        }

        // 6. Recent provider registrations
        $recentProviders = Provider::with('user')
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get();

        // 7. Recent rating/review submissions
        $recentReviews = ProviderRating::with('provider')
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get();

        return view('superadmin.dashboard', compact(
            'totalProviders',
            'pendingApprovals',
            'approvedProviders',
            'rejectedProviders',
            'suspendedProviders',
            'draftProviders',
            'totalDrivers',
            'totalMechanics',
            'averageCustomerRating',
            'totalReviews',
            'providersByBusinessType',
            'recentProviders',
            'recentReviews'
        ));
    }

    public function superadmin_layout()
    {
        return view('superadmin.layout');
    }
}
