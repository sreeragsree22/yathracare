git remote add origin https://github.com/sreeragsree22/yathracare.git<?php

namespace App\Services;

use App\Http\Controllers\SuperAdmin\BrandController;
use App\Models\Brand;
use App\Models\ProviderCustomBrand;
use App\Models\User;
use App\Models\VehicleType;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

class CustomBrandService
{
    /**
     * Collapse internal whitespace and trim leading/trailing spaces.
     */
    public function cleanDisplayName(string $raw): string
    {
        return trim(preg_replace('/\s+/u', ' ', trim($raw)) ?? '');
    }

    /**
     * Canonical lowercase normalized name stored in DB unique index.
     */
    public function normalizeName(string $raw): string
    {
        return mb_strtolower($this->cleanDisplayName($raw), 'UTF-8');
    }

    /**
     * Alphanumeric-only key for catching separator/punctuation duplicates (e.g. Maruti-Suzuki vs Maruti Suzuki).
     */
    public function compactKey(string $raw): string
    {
        return preg_replace('/[^a-z0-9]+/', '', strtolower($this->cleanDisplayName($raw))) ?? '';
    }

    /**
     * Resolve vehicle_category matching canonical Super Admin categories case-insensitively when possible.
     */
    public function resolveVehicleCategory(?string $rawCategory): string
    {
        $clean = $this->cleanDisplayName((string) ($rawCategory ?? ''));
        if ($clean === '') {
            return 'Cars & SUVs';
        }

        $categories = $this->getOrderedCategoryNames();
        $lower = strtolower($clean);
        foreach ($categories as $cat) {
            if (strtolower($cat) === $lower) {
                return $cat;
            }
        }

        // Common singular/short aliases from vehicle selection screens
        $aliasMap = [
            'car' => 'Cars & SUVs',
            'cars' => 'Cars & SUVs',
            'cars & suvs' => 'Cars & SUVs',
            'four wheeler' => 'Cars & SUVs',
            'four wheeler / car' => 'Cars & SUVs',
            'bike' => 'Motorcycles & Scooters',
            'bikes' => 'Motorcycles & Scooters',
            'two wheeler' => 'Motorcycles & Scooters',
            'two wheeler / bike' => 'Motorcycles & Scooters',
            'three wheeler' => 'Three-Wheelers & Auto Rickshaws',
            'three wheeler / auto' => 'Three-Wheelers & Auto Rickshaws',
            'auto' => 'Three-Wheelers & Auto Rickshaws',
            'ev' => 'Electric Vehicle Brands',
            'ev / electric' => 'Electric Vehicle Brands',
            'electric' => 'Electric Vehicle Brands',
            'truck' => 'Trucks & Heavy Commercial Vehicles',
            'trucks' => 'Trucks & Heavy Commercial Vehicles',
            'commercial vehicle' => 'Trucks & Heavy Commercial Vehicles',
            'bus' => 'Buses & Coaches',
            'buses' => 'Buses & Coaches',
            'van' => 'Vans & Light Commercial Vehicles',
            'vans' => 'Vans & Light Commercial Vehicles',
            'tractor' => 'Tractors & Agricultural Vehicles',
            'tractors' => 'Tractors & Agricultural Vehicles',
        ];

        return $aliasMap[$lower] ?? $clean;
    }

    /**
     * Ordered list of canonical + active DB vehicle categories.
     */
    public function getOrderedCategoryNames(): array
    {
        $canonicalOrder = BrandController::CANONICAL_CATEGORIES;
        $categoryNames = $canonicalOrder;

        if (Schema::hasTable('vehicle_types')) {
            $dbCats = VehicleType::where('status', 1)
                ->orderBy('id', 'asc')
                ->pluck('name')
                ->toArray();

            if (!empty($dbCats)) {
                $ordered = [];
                foreach ($canonicalOrder as $c) {
                    if (in_array($c, $dbCats, true)) {
                        $ordered[] = $c;
                    }
                }
                foreach ($dbCats as $c) {
                    $clean = trim((string) $c);
                    if ($clean !== '' && !in_array($clean, $ordered, true)) {
                        $ordered[] = $clean;
                    }
                }
                $categoryNames = $ordered;
            }
        }

        return $categoryNames;
    }

    public function formatBrandLogoUrl(?string $logo): string
    {
        if (empty($logo)) {
            return asset('superadmin_assets/img/logo-small.png');
        }
        $clean = ltrim(trim((string) $logo), '/');
        if (str_starts_with($clean, 'http://') || str_starts_with($clean, 'https://')) {
            return $clean;
        }
        if (str_starts_with($clean, 'uploads/') || str_starts_with($clean, 'superadmin_assets/') || str_starts_with($clean, 'assets/')) {
            return asset($clean);
        }
        return asset('storage/' . $clean);
    }

    public function formatOfficialBrandItem(Brand $brand, ?string $resolvedCategory = null): array
    {
        $cat = $resolvedCategory ?: (trim((string) ($brand->vehicle_category ?: 'Cars & SUVs')));
        return [
            'id' => $brand->id,
            'name' => $brand->name,
            'slug' => $brand->slug ?: Str::slug((string) $brand->name),
            'vehicle_category' => $cat,
            'logo_url' => $this->formatBrandLogoUrl($brand->logo),
            'source' => 'catalog',
            'is_custom' => false,
            'status' => 'approved',
            'approval_status' => 'approved',
        ];
    }

    /**
     * Check exact duplicates and close spelling variations against the official catalog
     * and the authenticated user's custom brands.
     */
    public function analyzeBrandCandidate(User $user, string $rawName, string $vehicleCategory): array
    {
        $displayName = $this->cleanDisplayName($rawName);
        $normName = $this->normalizeName($displayName);
        $compact = $this->compactKey($displayName);
        $targetCatLower = strtolower($vehicleCategory);

        $exactCatalogSameCategory = null;
        $exactCustomSameCategory = null;
        $suggestions = [];
        $seenSuggestionKeys = [];

        $addSuggestion = function (array $item) use (&$suggestions, &$seenSuggestionKeys) {
            $key = strtolower(($item['source'] ?? '') . '|' . ($item['vehicle_category'] ?? '') . '|' . ($item['name'] ?? ''));
            if (!isset($seenSuggestionKeys[$key])) {
                $seenSuggestionKeys[$key] = true;
                $suggestions[] = $item;
            }
        };

        $isFuzzyMatch = function (string $candCompact) use ($compact): ?array {
            if (strlen($compact) < 4 || strlen($candCompact) < 4 || $candCompact === $compact) {
                return null;
            }
            $maxDist = strlen($compact) <= 6 ? 1 : 2;
            $dist = levenshtein($compact, $candCompact);
            if ($dist <= 0 || $dist > $maxDist) {
                return null;
            }
            $percent = 0.0;
            similar_text($compact, $candCompact, $percent);
            if ($percent < 80.0) {
                return null;
            }
            return ['distance' => $dist, 'similarity' => round($percent, 1)];
        };

        // 1. Inspect official 260+ catalog brands
        if (Schema::hasTable('brands')) {
            $hasCatCol = Schema::hasColumn('brands', 'vehicle_category');
            $catalogBrands = Brand::where('status', 1)->orderBy('name', 'asc')->get();

            foreach ($catalogBrands as $b) {
                $bCat = $hasCatCol && !empty($b->vehicle_category)
                    ? trim((string) $b->vehicle_category)
                    : 'Cars & SUVs';
                $sameCat = strtolower($bCat) === $targetCatLower;

                $bNorm = $this->normalizeName((string) $b->name);
                $bCompact = $this->compactKey((string) $b->name);

                $isExact = ($bNorm === $normName) || ($compact !== '' && $bCompact === $compact);
                if ($isExact) {
                    if ($sameCat) {
                        $exactCatalogSameCategory ??= $b;
                    } else {
                        $item = $this->formatOfficialBrandItem($b, $bCat);
                        $item['match_type'] = 'exact_other_category';
                        $item['similarity'] = 100.0;
                        $addSuggestion($item);
                    }
                    continue;
                }

                if ($fuzzy = $isFuzzyMatch($bCompact)) {
                    $item = $this->formatOfficialBrandItem($b, $bCat);
                    $item['match_type'] = 'spelling_variation';
                    $item['distance'] = $fuzzy['distance'];
                    $item['similarity'] = $fuzzy['similarity'];
                    $addSuggestion($item);
                }
            }
        }

        // 2. Inspect user's existing custom brands in target category
        if (Schema::hasTable('provider_custom_brands')) {
            $userCustomBrands = ProviderCustomBrand::where('user_id', $user->id)
                ->where('status', '!=', ProviderCustomBrand::STATUS_REJECTED)
                ->get();

            foreach ($userCustomBrands as $cb) {
                $sameCat = strtolower((string) $cb->vehicle_category) === $targetCatLower;
                $cbCompact = $this->compactKey((string) $cb->name);
                $isExact = ($cb->normalized_name === $normName) || ($compact !== '' && $cbCompact === $compact);

                if ($isExact && $sameCat) {
                    $exactCustomSameCategory ??= $cb;
                    continue;
                }

                if ($sameCat && ($fuzzy = $isFuzzyMatch($cbCompact))) {
                    $item = $cb->toCatalogItemArray();
                    $item['match_type'] = 'spelling_variation';
                    $item['distance'] = $fuzzy['distance'];
                    $item['similarity'] = $fuzzy['similarity'];
                    $addSuggestion($item);
                }
            }
        }

        // Prioritize same-category and highest-similarity suggestions first
        usort($suggestions, function ($a, $b) use ($targetCatLower) {
            $aSame = strtolower($a['vehicle_category'] ?? '') === $targetCatLower ? 1 : 0;
            $bSame = strtolower($b['vehicle_category'] ?? '') === $targetCatLower ? 1 : 0;
            if ($aSame !== $bSame) {
                return $bSame <=> $aSame;
            }
            $simCmp = ($b['similarity'] ?? 0) <=> ($a['similarity'] ?? 0);
            if ($simCmp !== 0) {
                return $simCmp;
            }
            return ($a['distance'] ?? 99) <=> ($b['distance'] ?? 99);
        });

        return [
            'display_name' => $displayName,
            'normalized_name' => $normName,
            'compact_key' => $compact,
            'vehicle_category' => $vehicleCategory,
            'exact_catalog' => $exactCatalogSameCategory,
            'exact_custom' => $exactCustomSameCategory,
            'suggestions' => array_slice($suggestions, 0, 5),
        ];
    }

    /**
     * Create or resolve a provider custom brand.
     * Returns ['status_code' => 200|201|409, 'payload' => [...]].
     */
    public function createOrResolveCustomBrand(
        User $user,
        string $rawName,
        ?string $rawCategory = null,
        bool $forceCreate = false
    ): array {
        $category = $this->resolveVehicleCategory($rawCategory);
        $analysis = $this->analyzeBrandCandidate($user, $rawName, $category);

        if ($analysis['display_name'] === '') {
            return [
                'status_code' => 422,
                'payload' => [
                    'success' => false,
                    'message' => 'Brand name cannot be empty.',
                ],
            ];
        }

        // 1. Exact duplicate against official catalog in this category
        if ($analysis['exact_catalog'] !== null) {
            return [
                'status_code' => 200,
                'payload' => [
                    'success' => true,
                    'message' => 'Brand already exists in official catalog.',
                    'matched_existing' => true,
                    'data' => $this->formatOfficialBrandItem($analysis['exact_catalog'], $category),
                    'suggestions' => [],
                ],
            ];
        }

        // 2. Exact duplicate against user's existing custom brand in this category
        if ($analysis['exact_custom'] !== null) {
            return [
                'status_code' => 200,
                'payload' => [
                    'success' => true,
                    'message' => 'Custom brand already exists for this category.',
                    'matched_existing' => true,
                    'data' => $analysis['exact_custom']->toCatalogItemArray(),
                    'suggestions' => [],
                ],
            ];
        }

        // 3. Spelling variation / cross-category match suggestion (unless force_create=true)
        if (!$forceCreate && !empty($analysis['suggestions'])) {
            return [
                'status_code' => 409,
                'payload' => [
                    'success' => false,
                    'requires_confirmation' => true,
                    'message' => 'Possible matching brand(s) found. Select a suggested brand or pass force_create=true to add as a custom brand.',
                    'suggestions' => $analysis['suggestions'],
                ],
            ];
        }

        $providerId = $user->provider?->id;

        $customBrand = ProviderCustomBrand::firstOrCreate(
            [
                'user_id' => $user->id,
                'vehicle_category' => $category,
                'normalized_name' => $analysis['normalized_name'],
            ],
            [
                'provider_id' => $providerId,
                'name' => $analysis['display_name'],
                'status' => ProviderCustomBrand::STATUS_PENDING,
            ]
        );

        return [
            'status_code' => $customBrand->wasRecentlyCreated ? 201 : 200,
            'payload' => [
                'success' => true,
                'message' => $customBrand->wasRecentlyCreated
                    ? 'Custom brand added successfully.'
                    : 'Custom brand already exists for this category.',
                'matched_existing' => !$customBrand->wasRecentlyCreated,
                'data' => $customBrand->toCatalogItemArray(),
                'suggestions' => $analysis['suggestions'],
            ],
        ];
    }

    /**
     * Retrieve provider custom brands formatted for API consumers.
     */
    public function getUserCustomBrands(User $user, ?string $rawCategory = null, bool $includeRejected = false): array
    {
        if (!Schema::hasTable('provider_custom_brands')) {
            return [];
        }

        $query = ProviderCustomBrand::where('user_id', $user->id)
            ->orderBy('vehicle_category', 'asc')
            ->orderBy('name', 'asc');

        if (!$includeRejected) {
            $query->where('status', '!=', ProviderCustomBrand::STATUS_REJECTED);
        }

        if ($rawCategory !== null && trim($rawCategory) !== '') {
            $resolvedCat = $this->resolveVehicleCategory($rawCategory);
            $query->where('vehicle_category', $resolvedCat);
        }

        return $query->get()->map(fn (ProviderCustomBrand $cb) => $cb->toCatalogItemArray())->values()->all();
    }

    /**
     * Build merged category-wise catalog combining official brands (source='catalog', is_custom=false)
     * and the authenticated provider's custom brands (source='custom', is_custom=true).
     */
    public function getMergedCatalogForUser(User $user, ?string $rawCategory = null): array
    {
        $categoryNames = $this->getOrderedCategoryNames();
        $brandsByCategory = [];
        $catalogKeysByCat = [];

        if (Schema::hasTable('brands')) {
            $hasVehicleCategory = Schema::hasColumn('brands', 'vehicle_category');
            $allOfficial = Brand::where('status', 1)->orderBy('name', 'asc')->get();

            foreach ($allOfficial as $b) {
                $cat = $hasVehicleCategory && !empty($b->vehicle_category)
                    ? trim((string) $b->vehicle_category)
                    : 'Cars & SUVs';
                if (!in_array($cat, $categoryNames, true)) {
                    $categoryNames[] = $cat;
                }
                $compact = $this->compactKey((string) $b->name);
                $catalogKeysByCat[strtolower($cat)][$compact] = true;
                $brandsByCategory[$cat][] = $this->formatOfficialBrandItem($b, $cat);
            }
        }

        if (Schema::hasTable('provider_custom_brands')) {
            $customRows = ProviderCustomBrand::where('user_id', $user->id)
                ->where('status', '!=', ProviderCustomBrand::STATUS_REJECTED)
                ->orderBy('name', 'asc')
                ->get();

            foreach ($customRows as $cb) {
                $cat = trim((string) ($cb->vehicle_category ?: 'Cars & SUVs'));
                if (!in_array($cat, $categoryNames, true)) {
                    $categoryNames[] = $cat;
                }
                $compact = $this->compactKey((string) $cb->name);
                // If Super Admin already promoted/added an exact match to official catalog in this category, skip duplicate
                if (!empty($catalogKeysByCat[strtolower($cat)][$compact])) {
                    continue;
                }
                $brandsByCategory[$cat][] = $cb->toCatalogItemArray();
            }
        }

        $filterCat = ($rawCategory !== null && trim($rawCategory) !== '')
            ? strtolower($this->resolveVehicleCategory($rawCategory))
            : null;

        $categoriesPayload = [];
        foreach ($categoryNames as $catName) {
            if ($filterCat !== null && strtolower($catName) !== $filterCat) {
                continue;
            }
            $list = $brandsByCategory[$catName] ?? [];
            $categoriesPayload[] = [
                'name' => $catName,
                'slug' => Str::slug($catName),
                'brand_count' => count($list),
                'brands' => array_values($list),
            ];
        }

        return [
            'categories' => $categoriesPayload,
        ];
    }

    /**
     * Sync selected brand strings and optional custom_brands metadata during provider form saves:
     * - Deduplicates case-insensitively while aligning exact official catalog names to catalog casing.
     * - Persists custom brands in provider_custom_brands with their vehicle_category.
     * - Never deletes previously saved custom brands when deselected from a service.
     */
    public function syncBrandsFromProviderSave(
        User $user,
        array $selectedBrands,
        ?array $customBrandsPayload = null,
        ?string $fallbackCategory = null
    ): array {
        $defaultCategory = $this->resolveVehicleCategory($fallbackCategory);
        $providerId = $user->provider?->id;

        // Build lookup maps for official catalog brands (case/separator-insensitive)
        $catalogLookup = [];
        if (Schema::hasTable('brands')) {
            $official = Brand::where('status', 1)->get(['id', 'name', 'vehicle_category']);
            foreach ($official as $b) {
                $key = $this->compactKey((string) $b->name);
                if ($key !== '' && !isset($catalogLookup[$key])) {
                    $catalogLookup[$key] = $b->name;
                }
            }
        }

        // Map explicit custom_brands metadata [compactKey => vehicle_category]
        $explicitCategoryByKey = [];
        if (is_array($customBrandsPayload) && Schema::hasTable('provider_custom_brands')) {
            foreach ($customBrandsPayload as $cbItem) {
                if (!is_array($cbItem) || empty($cbItem['name'])) {
                    continue;
                }
                $cbName = $this->cleanDisplayName((string) $cbItem['name']);
                if ($cbName === '') {
                    continue;
                }
                $cbCat = $this->resolveVehicleCategory($cbItem['vehicle_category'] ?? $defaultCategory);
                $cbKey = $this->compactKey($cbName);
                $explicitCategoryByKey[$cbKey] = $cbCat;

                // Do not duplicate an official catalog brand in the same category
                $existsInCatalogSameCat = Schema::hasTable('brands') && Brand::where('status', 1)
                    ->where('vehicle_category', $cbCat)
                    ->get(['name'])
                    ->contains(fn ($b) => $this->compactKey((string) $b->name) === $cbKey);

                if (!$existsInCatalogSameCat) {
                    ProviderCustomBrand::firstOrCreate(
                        [
                            'user_id' => $user->id,
                            'vehicle_category' => $cbCat,
                            'normalized_name' => $this->normalizeName($cbName),
                        ],
                        [
                            'provider_id' => $providerId,
                            'name' => $cbName,
                            'status' => ProviderCustomBrand::STATUS_PENDING,
                        ]
                    );
                }
            }
        }

        // Deduplicate & preserve selected brand strings while ensuring any new custom brand string is recorded
        $existingUserCustom = Schema::hasTable('provider_custom_brands')
            ? ProviderCustomBrand::where('user_id', $user->id)->get()
            : collect();
        $userCustomByKey = [];
        foreach ($existingUserCustom as $uc) {
            $k = $this->compactKey((string) $uc->name);
            if ($k !== '' && !isset($userCustomByKey[$k])) {
                $userCustomByKey[$k] = $uc;
            }
        }

        $cleanSelected = [];
        $seenKeys = [];

        foreach ($selectedBrands as $raw) {
            if (!is_scalar($raw) || is_bool($raw)) {
                continue;
            }
            $clean = $this->cleanDisplayName((string) $raw);
            if ($clean === '') {
                continue;
            }
            $key = $this->compactKey($clean);
            $dedupKey = $key !== '' ? $key : $this->normalizeName($clean);
            if (isset($seenKeys[$dedupKey])) {
                continue;
            }
            $seenKeys[$dedupKey] = true;

            // Prefer canonical catalog casing if it matches an official brand without explicit custom category override
            if (isset($catalogLookup[$key]) && !isset($explicitCategoryByKey[$key])) {
                $cleanSelected[] = $catalogLookup[$key];
                continue;
            }

            if (isset($userCustomByKey[$key])) {
                $cleanSelected[] = $userCustomByKey[$key]->name;
                continue;
            }

            // Record brand string into provider_custom_brands if it is custom
            if (Schema::hasTable('provider_custom_brands') && $key !== '' && !isset($catalogLookup[$key])) {
                $targetCat = $explicitCategoryByKey[$key] ?? $defaultCategory;
                $created = ProviderCustomBrand::firstOrCreate(
                    [
                        'user_id' => $user->id,
                        'vehicle_category' => $targetCat,
                        'normalized_name' => $this->normalizeName($clean),
                    ],
                    [
                        'provider_id' => $providerId,
                        'name' => $clean,
                        'status' => ProviderCustomBrand::STATUS_PENDING,
                    ]
                );
                $userCustomByKey[$key] = $created;
                $cleanSelected[] = $created->name;
            } else {
                $cleanSelected[] = $clean;
            }
        }

        return $cleanSelected;
    }
}
