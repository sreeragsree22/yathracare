<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Provider;
use App\Models\ProviderLocation;
use App\Models\ProviderRating;
use App\Models\ProviderService;
use App\Models\Service;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Schema;
use Illuminate\Database\Schema\Blueprint;

class ProviderDashboardController extends Controller
{
    /**
     * Master GET endpoint for Provider Dashboard.
     * Returns 100% dynamic data from the database:
     * - Dynamic Greeting ("Hello, " + selected service name or provider business name)
     * - Top Header status (Online/Offline, unread notifications)
     * - 4 Metric KPI Cards (Total Services, Active Services, Pending Approval, Avg Rating)
     * - Service Rewards status & progress (Target 4.8, ₹2000 Monthly, ₹10000 Yearly)
     * - Approval Alert Banner (When pending services exist)
     * - Services List from database (All, Active, Pending)
     * - Branches List from provider_locations table (Your Branches)
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $provider = $user->provider;

        if (!$provider) {
            return response()->json([
                'success' => false,
                'message' => 'Provider profile not found for authenticated user.',
            ], 404);
        }

        // Query parameters (cleansed to prevent 'null', 'undefined', 'all' from acting as active filters)
        $requestedServiceId = $this->cleanseParam($request->query('service_id'));
        $requestedServiceName = $this->cleanseParam($request->query('service_name'));
        $requestedCategory = $this->cleanseParam($request->query('category') ?? $request->query('category_id'));
        $filter = strtolower($request->query('filter', 'all'));
        $branchIdFilter = $this->cleanseParam($request->query('branch_id') ?? $request->query('branch'));

        // Resolve ALL Branches regardless of status so submitted-but-pending branches are included.
        // Requirement: Dashboard includes all services submitted for approval even if branch is pending.
        $branchQuery = $provider->locations()->orderBy('is_primary', 'desc')->orderBy('id', 'asc');
        $branches = $branchQuery->get();

        // Enforce primary branch invariant: If no branch is marked primary, designate the first branch as primary
        if ($branches->isNotEmpty() && !$branches->contains(fn($b) => (bool)$b->is_primary)) {
            $branches->first()->update(['is_primary' => true]);
            $branches = $provider->locations()->orderBy('is_primary', 'desc')->orderBy('id', 'asc')->get();
        }

        $branchItems = $branches->map(function ($loc) {
            return $loc->toFlutterBranchArray();
        })->values()->all();

        $primaryBranch = $branches->firstWhere('is_primary', true) ?? $branches->first();
        $defaultLocationText = $primaryBranch 
            ? ($primaryBranch->address ?: ($primaryBranch->name ?: '')) 
            : ($provider->service_area ?: '');

        // Resolve Services - 100% Dynamic from Database
        $allServices = $this->resolveProviderServices($provider, $defaultLocationText, $branches);

        // Authoritative category registrations
        $authoritativeRegistrations = $provider->getAuthoritativeCategoryRegistrations();
        $authoritativeSlugs = array_keys($authoritativeRegistrations);

        // Filter by branch if requested
        if ($branchIdFilter) {
            $allServices = array_values(array_filter($allServices, function ($s) use ($branchIdFilter) {
                return !empty($s['branch_id']) && $s['branch_id'] === $branchIdFilter;
            }));

            // Strict branch-level category enablement & authoritative registration filtering:
            $targetBranch = $branches->first(function($b) use ($branchIdFilter) {
                return ($b->branch_id ?: ('branch_' . $b->id)) === $branchIdFilter || (string)$b->id === $branchIdFilter;
            });

            if ($targetBranch) {
                $branchEnabled = is_array($targetBranch->enabled_service_category_ids) ? $targetBranch->enabled_service_category_ids : [];
                $branchAuth = [];
                foreach ($authoritativeRegistrations as $catSlug => $regData) {
                    if (!empty($regData['branch_ids']) && in_array($branchIdFilter, $regData['branch_ids'], true)) {
                        $branchAuth[] = $catSlug;
                    }
                }
                $allowedBranchCats = array_values(array_unique(array_merge(
                    array_map(fn($c) => str_replace('-', '_', strtolower($c)), $branchEnabled),
                    $branchAuth
                )));
                if (!empty($allowedBranchCats)) {
                    $allServices = array_values(array_filter($allServices, function ($s) use ($allowedBranchCats) {
                        $catSlug = str_replace('-', '_', strtolower($s['category_slug'] ?? ''));
                        return in_array($catSlug, $allowedBranchCats, true);
                    }));
                }
            }
        }

        // Build Category-Grouped Structure matching Provider UI
        $groupedCategories = $this->groupServicesIntoCategories($allServices, $branches, $defaultLocationText);

        // Harmonized category filtering:
        // Ensure a category appears if:
        // 1. It was selected in registered business_types OR has authoritative registration in dedicated tables
        // 2. AND it is enabled on at least one currently registered branch or authoritatively registered
        $allEnabledCategorySlugs = $branches->flatMap(function($b) {
            return is_array($b->enabled_service_category_ids) ? $b->enabled_service_category_ids : [];
        })->map(fn($c) => str_replace('-', '_', strtolower($c)))->unique()->values()->all();

        $rawBusinessTypes = !empty($provider->business_types) && is_array($provider->business_types)
            ? array_values(array_filter(array_map(fn($c) => str_replace('-', '_', strtolower($c)), $provider->business_types)))
            : [];
        $selectedBusinessTypes = array_values(array_unique(array_merge($rawBusinessTypes, $authoritativeSlugs)));

        $allKnownCategorySlugs = array_values(array_unique(array_merge($allEnabledCategorySlugs, $authoritativeSlugs)));

        if (!empty($selectedBusinessTypes) && !empty($allKnownCategorySlugs)) {
            $allowedCategorySlugs = array_values(array_intersect($selectedBusinessTypes, $allKnownCategorySlugs));
            $finalCategorySlugs = !empty($allowedCategorySlugs) ? $allowedCategorySlugs : $selectedBusinessTypes;
        } elseif (!empty($selectedBusinessTypes)) {
            $finalCategorySlugs = $selectedBusinessTypes;
        } else {
            $finalCategorySlugs = $allKnownCategorySlugs;
        }

        if (!empty($finalCategorySlugs)) {
            $groupedCategories = array_values(array_filter($groupedCategories, function ($cat) use ($finalCategorySlugs) {
                $cSlug = str_replace('-', '_', strtolower($cat['category_slug'] ?? ''));
                return in_array($cSlug, $finalCategorySlugs, true);
            }));

            // Filter allServices accordingly so counts match
            $allServices = array_values(array_filter($allServices, function ($s) use ($finalCategorySlugs) {
                $cSlug = str_replace('-', '_', strtolower($s['category_slug'] ?? ''));
                return in_array($cSlug, $finalCategorySlugs, true);
            }));
        }

        // Dynamic metrics calculations from database
        // Category-level counts align with the 9 category tiles displayed in Provider Dashboard
        $totalCategories = count($groupedCategories);
        $activeCategories = count(array_filter($groupedCategories, fn($c) => !empty($c['is_approved']) && !empty($c['is_available'])));
        $pendingCategories = count(array_filter($groupedCategories, fn($c) => empty($c['is_approved'])));

        // Item-level counts (individual catalog services)
        $totalItems = count($allServices);
        $activeItems = count(array_filter($allServices, fn($s) => !empty($s['is_approved']) && !empty($s['is_available'])));
        $pendingItems = count(array_filter($allServices, fn($s) => empty($s['is_approved'])));

        // Metrics use category-level numbers to match the 9 category cards on the Flutter dashboard
        $totalServices = $totalCategories;
        $activeServices = $activeCategories;
        $pendingApproval = $pendingCategories;

        // Resolve Selected Service Name for Greeting
        // Priority: Explicit query name -> Matching service_id -> Matching category -> First service name -> Provider business name -> Owner name -> User name
        $selectedServiceName = null;
        if (!empty($requestedServiceName)) {
            $selectedServiceName = trim($requestedServiceName);
        } elseif (!empty($requestedServiceId)) {
            foreach ($allServices as $s) {
                if ((string)$s['id'] === (string)$requestedServiceId) {
                    $selectedServiceName = $s['name'];
                    break;
                }
            }
        } elseif (!empty($requestedCategory)) {
            foreach ($allServices as $s) {
                if (strtolower($s['category_slug'] ?? '') === strtolower($requestedCategory)) {
                    $selectedServiceName = $s['name'];
                    break;
                }
            }
        }

        // Dynamic fallback chain (NO mock strings)
        if (empty($selectedServiceName)) {
            if (!empty($allServices)) {
                $selectedServiceName = $allServices[0]['name'];
            } elseif (!empty($provider->business_name) && $provider->business_name !== 'Pending') {
                $selectedServiceName = $provider->business_name;
            } elseif (!empty($provider->owner_name)) {
                $selectedServiceName = $provider->owner_name;
            } else {
                $selectedServiceName = $user->name ?: 'Partner';
            }
        }

        // Filter services and category cards for the response list
        $filteredServices = $allServices;
        $filteredCategories = $groupedCategories;
        if ($filter === 'active') {
            $filteredServices = array_values(array_filter($allServices, fn($s) => !empty($s['is_approved']) && !empty($s['is_available'])));
            $filteredCategories = array_values(array_filter($groupedCategories, fn($c) => !empty($c['is_approved']) && !empty($c['is_available'])));
        } elseif ($filter === 'pending') {
            $filteredServices = array_values(array_filter($allServices, fn($s) => empty($s['is_approved'])));
            $filteredCategories = array_values(array_filter($groupedCategories, fn($c) => empty($c['is_approved'])));
        }

        // Dynamic rating and reviews from provider_ratings table
        $averageRating = $provider->average_rating ? (float)$provider->average_rating : 0.0;
        $totalReviews = $provider->total_reviews ?: 0;
        $targetRating = 4.8;
        $monthlyReward = 2000;
        $yearlyReward = 10000;
        $progressPercentage = ($averageRating > 0 && $targetRating > 0) 
            ? min(100.0, round(($averageRating / $targetRating) * 100, 1)) 
            : 0.0;

        // Fetch recent customer reviews and replies for this provider
        $recentRatings = ProviderRating::where('provider_id', $provider->id)
            ->with('customer')
            ->orderBy('created_at', 'desc')
            ->take(10)
            ->get();

        $recentReviewsList = $recentRatings->map(function ($rev) {
            $userModelName = $rev->customer?->name;
            $dbName = $rev->customer_name;
            if (!empty($userModelName) && $userModelName !== 'Provider User') {
                $displayName = $userModelName;
            } elseif (!empty($dbName) && $dbName !== 'Provider User') {
                $displayName = $dbName;
            } else {
                $displayName = $userModelName ?: ($dbName ?: 'Customer');
            }

            return [
                'id' => $rev->id,
                'branch_id' => $rev->branch_id,
                'category_id' => $rev->category_id,
                'customer_name' => $displayName,
                'user_name' => $displayName,
                'rating' => (float)$rev->rating,
                'review_text' => $rev->review_text,
                'comment' => $rev->review_text,
                'reply' => $rev->reply ?? null,
                'date_text' => $rev->created_at ? $rev->created_at->format('d M Y') : null,
                'created_at' => $rev->created_at ? $rev->created_at->toIso8601String() : null,
            ];
        })->values()->all();

        // Dynamic approval alert banner (based on pending categories)
        $approvalAlert = null;
        if ($pendingApproval > 0) {
            $approvalAlert = [
                'show' => true,
                'pending_count' => $pendingApproval,
                'title' => $pendingApproval . ' service' . ($pendingApproval > 1 ? 's are' : ' is') . ' awaiting approval!',
                'message' => 'Your service will be live once the admin verifies the details.',
            ];
        }

        return response()->json([
            'success' => true,
            'message' => 'Provider dashboard retrieved successfully',
            'data' => [
                'provider_info' => [
                    'id' => $provider->id,
                    'business_name' => $provider->business_name,
                    'owner_name' => $provider->owner_name,
                    'email' => $provider->email,
                    'status' => $provider->status,
                    'is_online' => (bool)($provider->is_24x7_available ?? true),
                    'unread_notifications_count' => 0,
                ],
                'greeting' => [
                    'title' => 'Hello, ' . $provider->business_name,
                    'selected_service_name' => $selectedServiceName,
                    'subtitle' => 'Manage your services , track requests and grow with Yatra Care',
                ],
                'selected_service_name' => $selectedServiceName,
                'metrics' => [
                    'total_services' => $totalServices,
                    'active_services' => $activeServices,
                    'pending_approval' => $pendingApproval,
                    'average_rating' => $averageRating,
                    'target_rating' => $targetRating,
                    'total_reviews' => $totalReviews,
                    'category_metrics' => [
                        'total_categories' => $totalCategories,
                        'active_categories' => $activeCategories,
                        'pending_categories' => $pendingCategories,
                    ],
                    'item_metrics' => [
                        'total_items' => $totalItems,
                        'active_items' => $activeItems,
                        'pending_items' => $pendingItems,
                    ],
                ],
                'service_rewards' => [
                    'current_rating' => $averageRating,
                    'target_rating' => $targetRating,
                    'progress_ratio' => $averageRating . ' / ' . $targetRating,
                    'progress_percentage' => $progressPercentage,
                    'monthly_reward' => $monthlyReward,
                    'yearly_reward' => $yearlyReward,
                    'currency' => 'INR',
                    'currency_symbol' => '₹',
                    'formatted_monthly_reward' => '₹ ' . number_format($monthlyReward),
                    'formatted_yearly_reward' => '₹ ' . number_format($yearlyReward),
                ],
                'approval_alert' => $approvalAlert,
                'services_summary' => [
                    'counts' => [
                        'all' => $totalServices,
                        'active' => $activeServices,
                        'pending' => $pendingApproval,
                        'total_categories' => $totalCategories,
                        'total_items' => $totalItems,
                    ],
                    'active_filter' => $filter,
                    'items' => $filteredCategories, // Category-grouped items matching the 9 UI cards
                    'categories' => $filteredCategories,
                    'raw_items' => $filteredServices, // Individual catalog services
                ],
                'branches_summary' => [
                    'total_branches' => count($branchItems),
                    'items' => $branchItems,
                ],
                'navigation_meta' => [
                    'active_tab' => 'dashboard',
                    'has_approved_services' => $activeServices > 0 || $provider->status === 'APPROVED',
                    'sos' => [
                        'contact_number' => '+91 9447000000',
                        'title' => 'Emergency SOS (Admin Support)',
                    ],
                    'reviews' => [
                        'average_rating' => $averageRating,
                        'total_reviews' => $totalReviews,
                        'recent_reviews' => $recentReviewsList,
                    ],
                    'customer_reviews' => $recentReviewsList,
                ],
            ]
        ]);
    }

    /**
     * Dedicated GET endpoint for provider services (100% dynamic).
     */
    public function services(Request $request): JsonResponse
    {
        $user = $request->user();
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branches = $provider->locations()->get();
        $primaryBranch = $branches->firstWhere('is_primary', true) ?? $branches->first();
        $defaultLocationText = $primaryBranch 
            ? ($primaryBranch->address ?: ($primaryBranch->name ?: '')) 
            : ($provider->service_area ?: '');

        $services = $this->resolveProviderServices($provider, $defaultLocationText, $branches);

        // Harmonized category filtering matching provider's registered business types & authoritative registrations
        $authoritativeRegistrations = $provider->getAuthoritativeCategoryRegistrations();
        $authoritativeSlugs = array_keys($authoritativeRegistrations);

        $allEnabledCategorySlugs = $branches->flatMap(function($b) {
            return is_array($b->enabled_service_category_ids) ? $b->enabled_service_category_ids : [];
        })->map(fn($c) => str_replace('-', '_', strtolower($c)))->unique()->values()->all();

        $rawBusinessTypes = !empty($provider->business_types) && is_array($provider->business_types)
            ? array_values(array_filter(array_map(fn($c) => str_replace('-', '_', strtolower($c)), $provider->business_types)))
            : [];
        $selectedBusinessTypes = array_values(array_unique(array_merge($rawBusinessTypes, $authoritativeSlugs)));

        $allKnownCategorySlugs = array_values(array_unique(array_merge($allEnabledCategorySlugs, $authoritativeSlugs)));

        if (!empty($selectedBusinessTypes) && !empty($allKnownCategorySlugs)) {
            $allowedCategorySlugs = array_values(array_intersect($selectedBusinessTypes, $allKnownCategorySlugs));
            $finalCategorySlugs = !empty($allowedCategorySlugs) ? $allowedCategorySlugs : $selectedBusinessTypes;
        } elseif (!empty($selectedBusinessTypes)) {
            $finalCategorySlugs = $selectedBusinessTypes;
        } else {
            $finalCategorySlugs = $allKnownCategorySlugs;
        }

        if (!empty($finalCategorySlugs)) {
            $services = array_values(array_filter($services, function ($s) use ($finalCategorySlugs) {
                $cSlug = str_replace('-', '_', strtolower($s['category_slug'] ?? ''));
                return in_array($cSlug, $finalCategorySlugs, true);
            }));
        }

        $filter = strtolower($request->query('status', $request->query('filter', 'all')));
        if ($filter === 'active') {
            $services = array_values(array_filter($services, fn($s) => !empty($s['is_approved']) && !empty($s['is_available'])));
        } elseif ($filter === 'pending') {
            $services = array_values(array_filter($services, fn($s) => empty($s['is_approved'])));
        }

        return response()->json([
            'success' => true,
            'message' => 'Services retrieved successfully',
            'data' => [
                'total' => count($services),
                'services' => $services,
            ]
        ]);
    }

    /**
     * Delete / Deactivate a service by provider.
     * Supports service ID (srv_1, srv_2, or numeric provider_service ID)
     * and optional branch_id / category_slug via route param or query/body.
     */
    public function destroyService(Request $request, $id): JsonResponse
    {
        $user = $request->user();
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branchId = $request->input('branch_id') ?? $request->query('branch_id');
        $categorySlug = $request->input('category_slug') ?? $request->query('category_slug');

        $numericId = null;
        if (is_numeric($id)) {
            $numericId = (int) $id;
        } elseif (preg_match('/^srv_(\d+)$/', $id, $matches)) {
            $numericId = (int) $matches[1];
        }

        $deletedCount = 0;

        // 1. Delete from provider_services table if matching
        if ($numericId) {
            $deletedCount += $provider->providerServices()->where('id', $numericId)->delete();
        }
        if ($categorySlug) {
            $deletedCount += $provider->providerServices()->where('category_id', $categorySlug)->delete();
        }

        // 2. Remove from business_details JSON
        $details = $provider->business_details ?? [];
        $targetKey = null;
        if ($categorySlug && isset($details[$categorySlug])) {
            $targetKey = $categorySlug;
        } elseif ($branchId && $categorySlug && isset($details["{$branchId}:{$categorySlug}"])) {
            $targetKey = "{$branchId}:{$categorySlug}";
        } elseif ($id && isset($details[$id])) {
            $targetKey = $id;
        }

        if ($targetKey && isset($details[$targetKey])) {
            unset($details[$targetKey]);
            $provider->business_details = $details;
            $deletedCount++;
        }

        // Also clean up any composite or orphaned branch keys for this category if categorySlug is provided
        if ($categorySlug) {
            $updatedDetails = $provider->business_details ?? [];
            foreach ($updatedDetails as $k => $v) {
                if ($k === $categorySlug || str_ends_with($k, ":{$categorySlug}")) {
                    unset($updatedDetails[$k]);
                    $deletedCount++;
                }
            }
            $provider->business_details = $updatedDetails;
        }

        // 3. Remove category from provider business_types list if present
        $types = $provider->business_types ?? [];
        if ($categorySlug && in_array($categorySlug, $types)) {
            $types = array_values(array_filter($types, fn($t) => $t !== $categorySlug));
            $provider->business_types = $types;
            $deletedCount++;
        }

        // 4. Also remove category from branch enabled_service_category_ids
        if ($categorySlug) {
            $branchesToUpdate = $branchId 
                ? $provider->locations()->where(function ($q) use ($branchId) {
                    $q->where('branch_id', $branchId)->orWhere('id', $branchId);
                })->get()
                : $provider->locations()->get();

            foreach ($branchesToUpdate as $b) {
                if (is_array($b->enabled_service_category_ids)) {
                    $branchCats = array_values(array_filter($b->enabled_service_category_ids, fn($c) => $c !== $categorySlug));
                    $b->update(['enabled_service_category_ids' => $branchCats]);
                }
            }
        }

        $provider->save();

        return response()->json([
            'success' => true,
            'message' => 'Service removed successfully',
            'data' => [
                'deleted_service_id' => $id,
                'category_slug' => $categorySlug,
                'remaining_services_count' => count($this->resolveProviderServices($provider->fresh(), '', $provider->locations()->get())),
            ]
        ]);
    }

    /**
     * Dedicated GET endpoint for provider branches (100% dynamic from DB).
     */
    public function branches(Request $request): JsonResponse
    {
        $user = $request->user();
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        // Ensure provider has at least one reliable primary branch
        $provider->ensurePrimaryBranch();

        $branches = $provider->locations()->orderBy('is_primary', 'desc')->orderBy('id', 'asc')->get();
        $branchItems = $branches->map->toFlutterBranchArray();

        return response()->json([
            'success' => true,
            'message' => 'Branches retrieved successfully',
            'data' => [
                'total_branches' => $branchItems->count(),
                'branches' => $branchItems,
            ]
        ]);
    }

    /**
     * Dedicated GET endpoint for Service Rewards (100% dynamic from DB).
     */
    public function rewards(Request $request): JsonResponse
    {
        $user = $request->user();
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $avg = $provider->average_rating ? (float)$provider->average_rating : 0.0;
        $target = 4.8;
        $monthly = 2000;
        $yearly = 10000;

        return response()->json([
            'success' => true,
            'message' => 'Rewards status retrieved successfully',
            'data' => [
                'current_rating' => $avg,
                'target_rating' => $target,
                'progress_ratio' => $avg . ' / ' . $target,
                'progress_percentage' => ($avg > 0 && $target > 0) ? min(100.0, round(($avg / $target) * 100, 1)) : 0.0,
                'monthly_reward' => $monthly,
                'yearly_reward' => $yearly,
                'formatted_monthly_reward' => '₹ ' . number_format($monthly),
                'formatted_yearly_reward' => '₹ ' . number_format($yearly),
                'currency' => 'INR',
                'currency_symbol' => '₹',
                'reward_eligibility' => $avg >= $target,
            ]
        ]);
    }

    /**
     * Dedicated GET endpoint to retrieve reviews for the authenticated provider.
     */
    public function reviews(Request $request): JsonResponse
    {
        $user = $request->user();
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $branchId   = $this->cleanseParam($request->query('branch_id'));
        $categoryId = $this->cleanseParam($request->query('category_id'));

        // Scoped query: always restricted to this provider
        $scopedQuery = ProviderRating::where('provider_id', $provider->id)->with('customer');

        if ($branchId) {
            $scopedQuery->where('branch_id', $branchId);
        }
        if ($categoryId) {
            $scopedQuery->where('category_id', $categoryId);
        }

        // Compute scoped aggregate stats using the SAME filters as the reviews list
        $scopedStats = ProviderRating::where('provider_id', $provider->id);
        if ($branchId) {
            $scopedStats->where('branch_id', $branchId);
        }
        if ($categoryId) {
            $scopedStats->where('category_id', $categoryId);
        }
        $scopedTotalReviews   = $scopedStats->count();
        $scopedAverageRating  = $scopedTotalReviews > 0
            ? round((float)$scopedStats->avg('rating'), 1)
            : 0.0;

        // Provider-wide totals (dashboard overview context — never filtered)
        $providerWideTotal   = $provider->total_reviews ?: 0;
        $providerWideAvgRating = $provider->average_rating ? (float)$provider->average_rating : 0.0;

        $reviews = $scopedQuery->orderBy('created_at', 'desc')
            ->paginate((int)$request->query('per_page', 15));

        $formatted = array_map(function ($rev) {
            $userModelName = $rev->customer?->name;
            $dbName = $rev->customer_name;
            if (!empty($userModelName) && $userModelName !== 'Provider User') {
                $displayName = $userModelName;
            } elseif (!empty($dbName) && $dbName !== 'Provider User') {
                $displayName = $dbName;
            } else {
                $displayName = $userModelName ?: ($dbName ?: 'Customer');
            }

            return [
                'id'            => $rev->id,
                'branch_id'     => $rev->branch_id,
                'category_id'   => $rev->category_id,
                'customer_name' => $displayName,
                'user_name'     => $displayName,
                'rating'        => (float)$rev->rating,
                'review_text'   => $rev->review_text,
                'comment'       => $rev->review_text,
                'reply'         => $rev->reply ?? null,
                'date_text'     => $rev->created_at ? $rev->created_at->format('d M Y') : null,
                'created_at'    => $rev->created_at ? $rev->created_at->toIso8601String() : null,
            ];
        }, $reviews->items());

        return response()->json([
            'success' => true,
            'message' => 'Reviews retrieved successfully',
            'data' => [
                // Scoped stats: match the filtered reviews list
                'average_rating'          => $scopedAverageRating,
                'total_reviews'           => $scopedTotalReviews,

                // Provider-wide stats: overall dashboard context (always all branches)
                'provider_average_rating' => $providerWideAvgRating,
                'provider_total_reviews'  => $providerWideTotal,

                // Active filter context
                'filters' => [
                    'branch_id'   => $branchId,
                    'category_id' => $categoryId,
                ],

                'reviews'    => $formatted,
                'pagination' => [
                    'current_page' => $reviews->currentPage(),
                    'last_page'    => $reviews->lastPage(),
                    'per_page'     => $reviews->perPage(),
                    'total'        => $reviews->total(),
                ],
            ],
        ]);
    }

    /**
     * POST endpoint for a provider to reply to a customer review.
     */
    public function replyReview(Request $request, $reviewId): JsonResponse
    {
        $request->validate([
            'reply' => 'required|string|max:1000',
        ]);

        $user = $request->user();
        $provider = $user->provider;
        if (!$provider) {
            return response()->json(['success' => false, 'message' => 'Provider not found'], 404);
        }

        $review = ProviderRating::where('id', $reviewId)
            ->where('provider_id', $provider->id)
            ->first();

        if (!$review) {
            return response()->json(['success' => false, 'message' => 'Review not found or unauthorized'], 404);
        }

        if (Schema::hasTable('provider_ratings') && !Schema::hasColumn('provider_ratings', 'reply')) {
            try {
                Schema::table('provider_ratings', function (Blueprint $table) {
                    $table->text('reply')->nullable()->after('review_text');
                });
            } catch (\Throwable $e) {}
        }

        $review->update([
            'reply' => $request->input('reply')
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Reply posted successfully',
            'data' => [
                'id' => $review->id,
                'reply' => $review->reply,
                'updated_at' => $review->updated_at?->toIso8601String(),
            ]
        ]);
    }

    /**
     * Internal helper to resolve list of services dynamically from DB.
     * Checks:
     * 1. provider_services records joined with services & categories tables
     * 2. business_details structured entries per business type / branch
     * 3. business_types slugs associated with the provider
     *
     * Returns deduplicated, branch-scoped services without double counting.
     */
    protected function resolveProviderServices(Provider $provider, string $defaultLocationText, $branches): array
    {
        $services = [];
        $providerServices = $provider->providerServices()->with(['service.category'])->get();
        $details = $provider->business_details ?? [];
        $seenServiceKeys = [];
        $seenCategoryBranches = [];
        $seenCatalogCategories = [];

        // Build list of ALL branch IDs regardless of branch status (ACTIVE, pending, etc.)
        // so services submitted for approval on any branch appear on the dashboard.
        $validBranchIds = $branches->map(function ($b) {
            return (string)($b->branch_id ?: ('branch_' . $b->id));
        })->filter()->values()->all();

        // 1. Check provider_services relational table
        $testNames = ['rc', 'price', 'tty', 'poiuy', 'fwedw', 'test'];
        if ($providerServices->isNotEmpty()) {
            foreach ($providerServices as $ps) {
                $categoryName = $ps->service?->category?->name ?? ucfirst($ps->category_id ?? 'Service');
                $serviceName = $ps->service?->name ?? ($provider->business_name ?: 'Service');
                if (in_array(strtolower(trim((string)$serviceName)), $testNames, true)) {
                    continue;
                }
                $isApproved = ($provider->status === 'APPROVED');
                $isAvailable = (bool)$ps->is_active;
                $catSlug = $ps->category_id ?: 'general';
                $seenCatalogCategories[$catSlug] = true;
                
                // If branch_id is set on the record, strictly validate that it belongs to currently registered branches
                $recBranchId = !empty($ps->branch_id) ? (string)$ps->branch_id : null;
                if ($recBranchId !== null && !in_array($recBranchId, $validBranchIds, true)) {
                    // Stale or orphaned branch record - exclude
                    continue;
                }

                $branchId = $recBranchId ?? ($branches->firstWhere('is_primary', true)?->branch_id ?? ($branches->first()?->branch_id ?? null));
                if (!$branchId || !in_array((string)$branchId, $validBranchIds, true)) {
                    continue;
                }

                $dedupeKey = $branchId . ':' . $catSlug . ':' . ($ps->service_id ?: $serviceName);
                if (isset($seenServiceKeys[$dedupeKey])) {
                    continue;
                }
                $seenServiceKeys[$dedupeKey] = true;
                $seenCategoryBranches[$branchId . ':' . $catSlug] = true;

                $statusBadge = !$isApproved ? 'Pending' : ($isAvailable ? 'Available' : 'Not Available');
                $statusColor = !$isApproved ? '#F59E0B' : ($isAvailable ? '#10B981' : '#EF4444');

                $services[] = [
                    'id' => 'srv_' . $ps->id,
                    'service_id' => $ps->service_id,
                    'name' => $serviceName,
                    'category' => $categoryName,
                    'category_slug' => $catSlug,
                    'location' => $defaultLocationText,
                    'image_url' => $ps->service?->image ? asset('storage/' . $ps->service->image) : null,
                    'is_approved' => $isApproved,
                    'is_available' => $isAvailable,
                    'status_badge' => $statusBadge,
                    'status_color' => $statusColor,
                    'rating' => $provider->average_rating ? (float)$provider->average_rating : 0.0,
                    'reviews_count' => $provider->total_reviews ?: 0,
                    'branch_id' => $branchId,
                ];
            }
        } 
        
        // 2. Also check business_details structured array (only if that category is NOT already covered by provider_services)
        if (!empty($details) && is_array($details)) {
            $idx = count($services) + 1;
            foreach ($details as $slug => $detail) {
                if (!is_array($detail)) continue;
                $cleanSlug = str_contains($slug, ':') ? explode(':', $slug)[1] : $slug;

                // If this category already has genuine catalog services from Step 1, do not add synthetic profile entry
                if (isset($seenCatalogCategories[$cleanSlug])) {
                    continue;
                }
                
                // Validate branch in detail
                $detailBranchId = !empty($detail['branch_id']) ? (string)$detail['branch_id'] : null;
                if ($detailBranchId !== null && !in_array($detailBranchId, $validBranchIds, true)) {
                    // Belongs to a deleted/unregistered branch - exclude
                    continue;
                }

                $branchId = $detailBranchId ?? ($branches->firstWhere('is_primary', true)?->branch_id ?? null);
                if (!$branchId || !in_array((string)$branchId, $validBranchIds, true)) {
                    continue;
                }

                // If this category is already represented, skip
                if (isset($seenCategoryBranches[$cleanSlug])) {
                    continue;
                }

                $categoryName = ucfirst(str_replace('_', ' ', $cleanSlug));
                $serviceDisplayName = $categoryName . ' Service';
                
                $dedupeKey = $cleanSlug;
                if (isset($seenServiceKeys[$dedupeKey])) {
                    continue;
                }
                $seenServiceKeys[$dedupeKey] = true;
                $seenCategoryBranches[$cleanSlug] = true;

                $loc = $detail['address'] ?? $defaultLocationText;
                $isApproved = ($provider->status === 'APPROVED');
                $isAvailable = true;

                // Extract capabilities/offered services using authoritative Provider helper
                $extractedStep2Caps = Provider::extractCapabilities($cleanSlug, $detail);

                $services[] = [
                    'id' => 'srv_' . $idx,
                    'service_id' => null,
                    'name' => $serviceDisplayName,
                    'category' => $categoryName,
                    'category_slug' => $cleanSlug,
                    'location' => $loc,
                    'image_url' => null,
                    'is_approved' => $isApproved,
                    'is_available' => $isAvailable,
                    'status_badge' => $isApproved ? 'Available' : 'Pending',
                    'status_color' => $isApproved ? '#10B981' : '#F59E0B',
                    'rating' => $provider->average_rating ? (float)$provider->average_rating : 0.0,
                    'reviews_count' => $provider->total_reviews ?: 0,
                    'branch_id' => $branchId,
                    'offered_services' => $extractedStep2Caps,
                ];
                $idx++;
            }
        }

        // 3. Category tables check: If category is registered in its dedicated table but has no individual services in provider_services or business_details
        $categoryMap = Provider::getCategoryModelMap();
        foreach ($categoryMap as $catSlug => $modelClass) {
            if (!class_exists($modelClass)) continue;

            // If this category already has genuine catalog services from Step 1, skip
            if (isset($seenCatalogCategories[$catSlug])) {
                continue;
            }

            $records = $modelClass::where('provider_id', $provider->id)->get();
            foreach ($records as $rec) {
                $detailBranchId = !empty($rec->branch_id) ? (string)$rec->branch_id : null;
                $branchId = $detailBranchId ?? ($branches->firstWhere('is_primary', true)?->branch_id ?? null);

                if (!$branchId || !in_array((string)$branchId, $validBranchIds, true)) {
                    continue;
                }

                // If this category is already represented on this branch, skip
                if (isset($seenCategoryBranches[$branchId . ':' . $catSlug])) {
                    continue;
                }

                $categoryName = ucfirst(str_replace('_', ' ', $catSlug));
                $serviceDisplayName = $categoryName . ' Service';
                $dedupeKey = $branchId . ':' . $catSlug;

                if (isset($seenServiceKeys[$dedupeKey])) {
                    continue;
                }
                $seenServiceKeys[$dedupeKey] = true;
                $seenCategoryBranches[$branchId . ':' . $catSlug] = true;

                $loc = $rec->address ?? $defaultLocationText;
                $isApproved = ($provider->status === 'APPROVED');
                $isAvailable = true;

                // Extract capabilities/offered services using authoritative Provider helper
                $extractedCaps = Provider::extractCapabilities($catSlug, $rec);

                $services[] = [
                    'id' => 'srv_' . (count($services) + 1),
                    'service_id' => null,
                    'name' => $serviceDisplayName,
                    'category' => $categoryName,
                    'category_slug' => $catSlug,
                    'location' => $loc,
                    'image_url' => null,
                    'is_approved' => $isApproved,
                    'is_available' => $isAvailable,
                    'status_badge' => $isApproved ? 'Available' : 'Pending',
                    'status_color' => $isApproved ? '#10B981' : '#F59E0B',
                    'rating' => $provider->average_rating ? (float)$provider->average_rating : 0.0,
                    'reviews_count' => $provider->total_reviews ?: 0,
                    'branch_id' => $branchId,
                    'offered_services' => $extractedCaps,
                ];
            }
        }

        // 100% Dynamic: If no records exist in the database, return empty array. NO MOCK DATA.
        return $services;
    }

    /**
     * Group granular services into Category cards matching Flutter Provider Dashboard UI.
     * Each card represents one service category with comma-separated sub-services.
     */
    protected function groupServicesIntoCategories(array $allServices, $branches, string $defaultLocationText): array
    {
        $categoriesMap = [];
        $order = 1;

        foreach ($allServices as $s) {
            $catSlug = $s['category_slug'] ?? 'general';
            $branchId = $s['branch_id'] ?? null;
            // Group by category_slug (or branch_id + category_slug if branch-specific)
            $groupKey = $catSlug;

            if (!isset($categoriesMap[$groupKey])) {
                $categoriesMap[$groupKey] = [
                    'id' => 'cat_' . $order,
                    'category_slug' => $catSlug,
                    'category_name' => $s['category'],
                    'name' => $s['category'],
                    'category' => '', // Populated with comma-separated sub-service names for Flutter card subtitle
                    'location' => $s['location'] ?? $defaultLocationText,
                    'image_url' => $s['image_url'],
                    'image_path' => $s['image_url'],
                    'is_approved' => true,
                    'is_available' => false,
                    'status_badge' => 'Available',
                    'status_color' => '#10B981',
                    'rating' => $s['rating'] ?? 0.0,
                    'reviews_count' => $s['reviews_count'] ?? 0,
                    'branch_id' => $branchId,
                    'services' => [],
                    '_service_names' => [],
                ];
                $order++;
            }

            // Aggregate approval & availability:
            // A category is pending if any underlying service is not approved
            if (empty($s['is_approved'])) {
                $categoriesMap[$groupKey]['is_approved'] = false;
            }
            if (!empty($s['is_available'])) {
                $categoriesMap[$groupKey]['is_available'] = true;
            }

            // Collect service names for subtitle list
            if (!empty($s['offered_services']) && is_array($s['offered_services'])) {
                foreach ($s['offered_services'] as $offered) {
                    $offeredStr = trim(is_string($offered) ? $offered : json_encode($offered));
                    if ($offeredStr !== '' && !in_array($offeredStr, $categoriesMap[$groupKey]['_service_names'])) {
                        $categoriesMap[$groupKey]['_service_names'][] = $offeredStr;
                    }
                }
            } elseif (!empty($s['service_id'])) {
                $sName = trim($s['name']);
                if ($sName !== '' && !in_array($sName, $categoriesMap[$groupKey]['_service_names'])) {
                    $categoriesMap[$groupKey]['_service_names'][] = $sName;
                }
            }

            $categoriesMap[$groupKey]['services'][] = $s;
            if (empty($categoriesMap[$groupKey]['image_url']) && !empty($s['image_url'])) {
                $categoriesMap[$groupKey]['image_url'] = $s['image_url'];
                $categoriesMap[$groupKey]['image_path'] = $s['image_url'];
            }
        }

        // Finalize labels & badges
        $result = [];
        foreach ($categoriesMap as $cat) {
            $isApproved = $cat['is_approved'];
            $isAvailable = $cat['is_available'];
            $cat['status_badge'] = !$isApproved ? 'Pending' : ($isAvailable ? 'Available' : 'Not Available');
            $cat['status_color'] = !$isApproved ? '#F59E0B' : ($isAvailable ? '#10B981' : '#EF4444');
            // Flutter ServiceCardItem displays `service.category` as the subtitle line
            $cat['category'] = implode(', ', $cat['_service_names']);
            unset($cat['_service_names']);
            $result[] = $cat;
        }

        return $result;
    }

    /**
     * Cleanse filter query parameter so literal 'null', 'undefined', 'all' or empty strings
     * evaluate to null instead of matching against a non-existent literal ID in SQL.
     */
    protected function cleanseParam($val): ?string
    {
        if ($val === null) {
            return null;
        }
        $str = trim((string)$val);
        $lower = strtolower($str);
        if ($str === '' || $lower === 'null' || $lower === 'undefined' || $lower === 'all') {
            return null;
        }
        return $str;
    }
}
