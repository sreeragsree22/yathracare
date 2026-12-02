@extends('superadmin.layout')

@section('content')
<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="page-title mb-1">Provider Details: {{ $provider->business_name ?? 'Provider #'.$provider->id }}</h4>
        <h6 class="text-muted mb-0">Comprehensive verification details, business assignment, document repository, and customer reviews</h6>
    </div>
    <div class="d-flex gap-2">
        <a href="{{ route('provider.index') }}" class="btn btn-outline-secondary">
            <i class="ti ti-arrow-left me-1"></i>Back to List
        </a>
    </div>
</div>

@if(session('success'))
<div class="alert alert-success alert-dismissible fade show" role="alert">
    <i class="ti ti-check me-2"></i>{{ session('success') }}
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
</div>
@endif

<div class="row g-4">
    <!-- Left Column: Business & Personal Info + Approval Status -->
    <div class="col-lg-6">
        <!-- 1. Approval Status & Actions Card -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-shield-check text-primary me-2"></i>Platform Approval Status</h5>
                <div>
                    @if($provider->status == 'APPROVED')
                        <span class="badge bg-success-subtle text-success fs-13 px-3 py-2 border border-success-subtle"><i class="ti ti-circle-check me-1"></i>APPROVED</span>
                    @elseif($provider->status == 'REJECTED')
                        <span class="badge bg-danger-subtle text-danger fs-13 px-3 py-2 border border-danger-subtle"><i class="ti ti-circle-x me-1"></i>REJECTED</span>
                    @elseif($provider->status == 'UNDER_REVIEW')
                        <span class="badge bg-warning-subtle text-warning fs-13 px-3 py-2 border border-warning-subtle"><i class="ti ti-clock me-1"></i>UNDER REVIEW</span>
                    @elseif($provider->status == 'SUSPENDED')
                        <span class="badge bg-secondary-subtle text-secondary fs-13 px-3 py-2 border border-secondary-subtle"><i class="ti ti-ban me-1"></i>SUSPENDED</span>
                    @else
                        <span class="badge bg-light text-dark fs-13 px-3 py-2 border">{{ $provider->status }}</span>
                    @endif
                </div>
            </div>
            <div class="card-body">
                <form action="{{ route('provider.status.update', $provider->id) }}" method="POST">
                    @csrf
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Update Approval Decision</label>
                        <select name="status" class="form-select" id="status-select" required>
                            <option value="UNDER_REVIEW" {{ $provider->status == 'UNDER_REVIEW' ? 'selected' : '' }}>Under Review (Pending)</option>
                            <option value="APPROVED" {{ $provider->status == 'APPROVED' ? 'selected' : '' }}>Approve Provider</option>
                            <option value="REJECTED" {{ $provider->status == 'REJECTED' ? 'selected' : '' }}>Reject Application</option>
                            <option value="SUSPENDED" {{ $provider->status == 'SUSPENDED' ? 'selected' : '' }}>Suspend Provider</option>
                        </select>
                    </div>

                    <div class="mb-3" id="rejection-reason-container" style="display: {{ in_array($provider->status, ['REJECTED', 'SUSPENDED']) ? 'block' : 'none' }};">
                        <label class="form-label fw-semibold text-danger">Reason for Rejection / Suspension</label>
                        <textarea name="rejection_reason" class="form-control" rows="3" placeholder="Provide clear reasoning for the provider to address...">{{ $provider->rejection_reason }}</textarea>
                        <small class="text-muted">This explanation is stored and returned to the provider in status API responses.</small>
                    </div>

                    <div class="d-flex justify-content-end">
                        <button type="submit" class="btn btn-primary px-4">
                            <i class="ti ti-device-floppy me-1"></i>Save Approval Status
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <!-- 2. Personal & Business Profile Card -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-building-store text-primary me-2"></i>Business & Owner Information</h5>
            </div>
            <div class="card-body p-0">
                <table class="table table-striped table-borderless mb-0">
                    <tbody>
                        <tr>
                            <td class="text-muted ps-4" style="width: 35%;">Provider ID</td>
                            <td class="fw-bold pe-4">#{{ $provider->id }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Business Name</td>
                            <td class="fw-semibold pe-4">{{ $provider->business_name ?? 'Not provided' }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Owner Name</td>
                            <td class="fw-semibold pe-4">{{ $provider->owner_name ?? 'Not provided' }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Email Address</td>
                            <td class="pe-4">{{ $provider->email ?? 'Not provided' }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Contact Numbers</td>
                            <td class="pe-4">
                                @if($provider->contact_numbers && is_array($provider->contact_numbers) && count($provider->contact_numbers) > 0)
                                    {{ implode(', ', $provider->contact_numbers) }}
                                @else
                                    <span class="text-muted">Not provided</span>
                                @endif
                            </td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">WhatsApp Numbers</td>
                            <td class="pe-4">
                                @if($provider->whatsapp_numbers && is_array($provider->whatsapp_numbers) && count($provider->whatsapp_numbers) > 0)
                                    <i class="ti ti-brand-whatsapp text-success me-1"></i>{{ implode(', ', $provider->whatsapp_numbers) }}
                                @else
                                    <span class="text-muted">Not provided</span>
                                @endif
                            </td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Service Area</td>
                            <td class="pe-4">{{ $provider->service_area ?? 'Not provided' }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Working Days</td>
                            <td class="pe-4">
                                @if(is_array($provider->working_days))
                                    {{ implode(', ', $provider->working_days) }}
                                @else
                                    {{ $provider->working_days ?? 'Not provided' }}
                                @endif
                            </td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Working Hours</td>
                            <td class="pe-4">
                                @if(is_array($provider->working_hours))
                                    {{ implode(' - ', $provider->working_hours) }}
                                @else
                                    {{ $provider->working_hours ?? 'Not provided' }}
                                @endif
                            </td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">24x7 Available</td>
                            <td class="pe-4">
                                @if($provider->is_24x7_available)
                                    <span class="badge bg-success-subtle text-success">Yes (24x7 Active)</span>
                                @else
                                    <span class="badge bg-light text-muted">No</span>
                                @endif
                            </td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Created At</td>
                            <td class="pe-4 text-muted small">{{ $provider->created_at ? $provider->created_at->format('d M Y, h:i A') : 'N/A' }}</td>
                        </tr>
                        <tr>
                            <td class="text-muted ps-4">Last Updated</td>
                            <td class="pe-4 text-muted small">{{ $provider->updated_at ? $provider->updated_at->format('d M Y, h:i A') : 'N/A' }}</td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- 3. Driver/Mechanic Special Profile Card (if exists) -->
        @if($driverProfile || $mechanicProfile)
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-steering-wheel text-primary me-2"></i>Dedicated Individual Profile</h5>
            </div>
            <div class="card-body">
                @if($driverProfile)
                <h6 class="fw-bold text-dark border-bottom pb-2">Driver Onboarding Data</h6>
                <div class="row g-2 mb-3 small">
                    <div class="col-sm-6"><strong>Full Name:</strong> {{ $driverProfile->full_name }}</div>
                    <div class="col-sm-6"><strong>Mobile:</strong> {{ $driverProfile->mobile_number }}</div>
                    <div class="col-sm-6"><strong>WhatsApp:</strong> {{ $driverProfile->whatsapp_number ?? $driverProfile->mobile_number }}</div>
                    <div class="col-sm-6"><strong>Gender:</strong> {{ $driverProfile->gender ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Address:</strong> {{ $driverProfile->address ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Work Area:</strong> {{ $driverProfile->work_area_name ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Location Coordinates:</strong> {{ ($driverProfile->latitude && $driverProfile->longitude) ? $driverProfile->latitude . ', ' . $driverProfile->longitude : 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>License/ID:</strong> {{ $driverProfile->id_number ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Experience:</strong> {{ $driverProfile->years_of_experience ? $driverProfile->years_of_experience.' Years' : 'Not provided' }}</div>
                    <div class="col-sm-12"><strong>About:</strong> {{ $driverProfile->about_me ?? 'Not provided' }}</div>
                </div>
                @endif

                @if($mechanicProfile)
                <h6 class="fw-bold text-dark border-bottom pb-2 mt-3">Mechanic Onboarding Data</h6>
                <div class="row g-2 small">
                    <div class="col-sm-6"><strong>Full Name:</strong> {{ $mechanicProfile->full_name }}</div>
                    <div class="col-sm-6"><strong>Mobile:</strong> {{ $mechanicProfile->mobile_number }}</div>
                    <div class="col-sm-6"><strong>WhatsApp:</strong> {{ $mechanicProfile->whatsapp_number ?? $mechanicProfile->mobile_number }}</div>
                    <div class="col-sm-6"><strong>Gender:</strong> {{ $mechanicProfile->gender ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Address:</strong> {{ $mechanicProfile->address ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Work Area:</strong> {{ $mechanicProfile->work_area_name ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Location Coordinates:</strong> {{ ($mechanicProfile->latitude && $mechanicProfile->longitude) ? $mechanicProfile->latitude . ', ' . $mechanicProfile->longitude : 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Certificate/ID:</strong> {{ $mechanicProfile->id_number ?? 'Not provided' }}</div>
                    <div class="col-sm-6"><strong>Owns Vehicle:</strong> {{ $mechanicProfile->owns_vehicle ? 'Yes' : 'No' }}</div>
                    <div class="col-sm-6"><strong>Experience:</strong> {{ $mechanicProfile->years_of_experience ? $mechanicProfile->years_of_experience.' Years' : 'Not provided' }}</div>
                    <div class="col-sm-12"><strong>About:</strong> {{ $mechanicProfile->about_me ?? 'Not provided' }}</div>
                </div>
                @endif
            </div>
        </div>
        @endif
    </div>

    <!-- Right Column: Business Type Assignment, Locations, Services, Ratings -->
    <div class="col-lg-6">
        <!-- 4. Feature 2: Assign Business/Service Types Card -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-tags text-primary me-2"></i>Assign Business / Service Types</h5>
                <span class="badge bg-primary-subtle text-primary">{{ $provider->businessAssignments->count() }} Assigned</span>
            </div>
            <div class="card-body">
                <p class="text-muted small mb-3">
                    Select the business/service types this provider is authorized to offer. Only assigned types will be accessible to the provider upon login.
                </p>

                <form action="{{ route('provider.assign.business', $provider->id) }}" method="POST">
                    @csrf
                    @php
                        $assignedSlugs = $provider->businessAssignments->pluck('business_type_slug')->map(function($s) {
                            return str_replace('-', '_', $s);
                        })->toArray();
                        if (empty($assignedSlugs) && is_array($provider->business_types)) {
                            $assignedSlugs = array_map(function($s) { return str_replace('-', '_', $s); }, $provider->business_types);
                        }
                    @endphp

                    <div class="row g-2 mb-3" style="max-height: 280px; overflow-y: auto;">
                        @foreach($supportedBusinessTypes as $slug => $label)
                        <div class="col-md-6">
                            <div class="form-check p-2 border rounded bg-light">
                                <input class="form-check-input ms-0 me-2" type="checkbox" name="business_types[]" value="{{ $slug }}" id="bt_{{ $slug }}" {{ in_array($slug, $assignedSlugs) ? 'checked' : '' }}>
                                <label class="form-check-label fw-semibold text-dark" for="bt_{{ $slug }}">
                                    {{ $label }}
                                </label>
                            </div>
                        </div>
                        @endforeach
                    </div>

                    <div class="d-flex justify-content-between align-items-center pt-2 border-top">
                        <small class="text-muted">Assignments take effect immediately on next API request.</small>
                        <button type="submit" class="btn btn-primary px-4">
                            <i class="ti ti-check me-1"></i>Save Business Assignments
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <!-- 5. Feature 3: Customer Ratings & Reviews Card -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-star text-warning me-2"></i>Customer Reviews & Ratings</h5>
                <div>
                    @if($provider->average_rating !== null)
                        <span class="badge bg-warning text-dark fw-bold fs-13 px-2 py-1">
                            <i class="ti ti-star-filled me-1"></i>{{ number_format($provider->average_rating, 1) }} / 10
                        </span>
                    @else
                        <span class="badge bg-light text-muted border">No reviews yet</span>
                    @endif
                </div>
            </div>
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between p-3 bg-light rounded mb-3">
                    <div>
                        <div class="fs-24 fw-bold text-dark">{{ $provider->average_rating !== null ? number_format($provider->average_rating, 1) : '0.0' }} <span class="fs-14 text-muted fw-normal">/ 10</span></div>
                        <div class="text-muted small">Based on {{ $provider->total_reviews }} customer {{ Str::plural('review', $provider->total_reviews) }}</div>
                    </div>
                    <div>
                        <i class="ti ti-message-2 text-primary fs-32"></i>
                    </div>
                </div>

                @if($provider->ratings->count() > 0)
                    <div style="max-height: 250px; overflow-y: auto;" class="d-flex flex-column gap-2">
                        @foreach($provider->ratings as $rating)
                        <div class="p-3 border rounded bg-white">
                            <div class="d-flex justify-content-between align-items-center mb-1">
                                <span class="fw-semibold text-dark">{{ $rating->customer_name ?? 'Anonymous Customer' }}</span>
                                <span class="badge bg-warning-subtle text-warning border border-warning-subtle fw-bold">
                                    ★ {{ $rating->rating }} / 10
                                </span>
                            </div>
                            @if($rating->booking_reference)
                                <div class="text-muted small mb-1"><i class="ti ti-receipt me-1"></i>Booking Ref: <code>{{ $rating->booking_reference }}</code></div>
                            @endif
                            @if($rating->review_text)
                                <p class="mb-1 text-secondary small">{{ $rating->review_text }}</p>
                            @endif
                            <div class="text-muted" style="font-size: 11px;">{{ $rating->created_at->format('d M Y, h:i A') }}</div>
                        </div>
                        @endforeach
                    </div>
                @else
                    <div class="text-center py-4 text-muted">
                        <i class="ti ti-star-off fs-24 d-block mb-1"></i>
                        No customer reviews submitted yet.
                    </div>
                @endif
            </div>
        </div>
    </div>
</div>

<!-- Full Width Rows: Locations, Services, Business-Specific Data, Photos, Documents -->
<div class="row g-4 mt-1">
    <!-- Locations Card -->
    <div class="col-md-12">
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-map-pin text-primary me-2"></i>Business Locations & Infrastructure</h5>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Address</th>
                                <th>Coordinates</th>
                                <th>Mechanic Count</th>
                                <th>Towing Vehicles</th>
                                <th>Drivers</th>
                                <th>Fuel Vans</th>
                                <th>Primary</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($provider->locations as $loc)
                            <tr>
                                <td>{{ $loop->iteration }}</td>
                                <td class="fw-semibold">{{ $loc->address }}</td>
                                <td class="text-muted small">
                                    @if($loc->latitude && $loc->longitude)
                                        {{ $loc->latitude }}, {{ $loc->longitude }}
                                    @else
                                        <span class="text-muted">Not provided</span>
                                    @endif
                                </td>
                                <td>{{ $loc->mechanic_count ?? 0 }}</td>
                                <td>{{ $loc->towing_vehicle_count ?? 0 }}</td>
                                <td>{{ $loc->driver_count ?? 0 }}</td>
                                <td>{{ $loc->fuel_van_count ?? 0 }}</td>
                                <td>
                                    @if($loc->is_primary)
                                        <span class="badge bg-success">Primary</span>
                                    @else
                                        <span class="badge bg-light text-muted">Branch</span>
                                    @endif
                                </td>
                            </tr>
                            @empty
                            <tr>
                                <td colspan="8" class="text-center py-3 text-muted">No business locations registered yet.</td>
                            </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Selected Catalog Services -->
    <div class="col-md-6">
        <div class="card border-0 shadow-sm h-100">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-tools text-primary me-2"></i>Catalog Services Selected</h5>
            </div>
            <div class="card-body">
                @if($provider->providerServices->count() > 0)
                    <div class="d-flex flex-wrap gap-2">
                        @foreach($provider->providerServices as $ps)
                            <span class="badge bg-light text-dark border p-2">
                                <i class="ti ti-tool me-1 text-primary"></i>{{ $ps->service->name ?? 'Service ID: '.$ps->service_id }}
                                @if(optional($ps->service)->category)
                                    <small class="text-muted">({{ $ps->service->category->name }})</small>
                                @endif
                            </span>
                        @endforeach
                    </div>
                @else
                    <p class="text-muted mb-0">No catalog services selected.</p>
                @endif
            </div>
        </div>
    </div>

    <!-- Staff & Availability Details -->
    <div class="col-md-6">
        <div class="card border-0 shadow-sm h-100">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-users text-primary me-2"></i>Staff Availability</h5>
            </div>
            <div class="card-body">
                @if($provider->staff_availability && is_array($provider->staff_availability) && count($provider->staff_availability) > 0)
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Category</th>
                                    <th>Roles & Counts</th>
                                    <th>24x7</th>
                                    <th>Branch Allocations</th>
                                </tr>
                            </thead>
                            <tbody>
                                @foreach($provider->staff_availability as $catKey => $staff)
                                    @php
                                        $catTitle = is_array($staff) ? ($staff['category_title'] ?? ucwords(str_replace('_', ' ', $catKey))) : ucwords(str_replace('_', ' ', $catKey));
                                        $pRole = is_array($staff) ? ($staff['primary_role'] ?? 'Primary Staff') : null;
                                        $pCount = is_array($staff) ? ($staff['primary_count'] ?? 0) : null;
                                        $sRole = is_array($staff) ? ($staff['secondary_role'] ?? null) : null;
                                        $sCount = is_array($staff) ? ($staff['secondary_count'] ?? 0) : null;
                                        $is24x7 = is_array($staff) ? (!empty($staff['is_24x7_available']) || !empty($staff['is_24x7'])) : false;
                                        $allocations = is_array($staff) && isset($staff['branch_staff_allocation']) && is_array($staff['branch_staff_allocation']) ? $staff['branch_staff_allocation'] : [];
                                    @endphp
                                    <tr>
                                        <td>
                                            <span class="badge bg-primary-subtle text-primary fw-bold">{{ $catTitle }}</span>
                                        </td>
                                        <td>
                                            @if($pRole)
                                                <div class="small fw-semibold text-dark">{{ $pRole }}: <span class="badge bg-light text-dark border">{{ $pCount }}</span></div>
                                            @endif
                                            @if($sRole && $sRole !== 'N/A')
                                                <div class="small text-muted mt-1">{{ $sRole }}: <span class="badge bg-light text-dark border">{{ $sCount }}</span></div>
                                            @endif
                                            @if(!$pRole && !$sRole)
                                                <span class="text-muted small">{{ is_array($staff) ? json_encode($staff) : $staff }}</span>
                                            @endif
                                        </td>
                                        <td>
                                            @if($is24x7)
                                                <span class="badge bg-success-subtle text-success">Yes</span>
                                            @else
                                                <span class="badge bg-light text-muted">No</span>
                                            @endif
                                        </td>
                                        <td>
                                            @if(!empty($allocations))
                                                <div class="d-flex flex-wrap gap-1">
                                                    @foreach($allocations as $bId => $cnt)
                                                        @php
                                                            $matchedLoc = $provider->locations->first(function($l) use ($bId) {
                                                                return ($l->branch_id ?: ('branch_'.$l->id)) === (string)$bId;
                                                            });
                                                            $bName = $matchedLoc ? ($matchedLoc->name ?: 'Branch') : (substr((string)$bId, 0, 16));
                                                        @endphp
                                                        <span class="badge bg-info-subtle text-info border border-info-subtle" title="{{ $bId }}">
                                                            {{ $bName }}: {{ $cnt }}
                                                        </span>
                                                    @endforeach
                                                </div>
                                            @else
                                                <span class="text-muted small">None</span>
                                            @endif
                                        </td>
                                    </tr>
                                @endforeach
                            </tbody>
                        </table>
                    </div>
                @else
                    <p class="text-muted mb-0">No staff availability records provided.</p>
                @endif
            </div>
        </div>
    </div>

    <!-- Uploaded Photos -->
    <div class="col-md-12">
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-photo text-primary me-2"></i>Uploaded Business & Work Photos</h5>
            </div>
            <div class="card-body">
                <h6 class="fw-bold text-dark mb-3"><i class="ti ti-photo me-1 text-primary"></i>Main Photos</h6>
                <div class="d-flex flex-wrap gap-3 mb-4">
                    @php
                        $hasMainPhotos = false;
                        $resolveMediaUrl = function($rawPath) {
                            if (empty($rawPath) || !is_string($rawPath)) return null;
                            if (str_starts_with($rawPath, 'http://') || str_starts_with($rawPath, 'https://')) {
                                return $rawPath;
                            }
                            // Route through dedicated superadmin media streaming endpoint
                            return route('provider.media', ['path' => $rawPath]);
                        };
                    @endphp
                    @if($provider->main_photos && is_array($provider->main_photos) && count($provider->main_photos) > 0)
                        @foreach($provider->main_photos as $cat => $photo)
                            @php
                                $photoPath = is_array($photo) ? ($photo['path'] ?? ($photo['url'] ?? '')) : $photo;
                                if (empty($photoPath)) continue;
                                $hasMainPhotos = true;
                                $photoUrl = $resolveMediaUrl($photoPath);
                            @endphp
                            <div class="border rounded p-2 text-center bg-white shadow-sm" style="width: 160px;">
                                <a href="{{ $photoUrl }}" target="_blank" class="d-block mb-1">
                                    <img src="{{ $photoUrl }}" 
                                         alt="Main Photo" 
                                         class="rounded"
                                         style="width: 100%; height: 110px; object-fit: cover;"
                                         onerror="this.onerror=null; this.src='data:image/svg+xml;utf8,<svg xmlns=\'http://www.w3.org/2000/svg\' width=\'140\' height=\'110\' viewBox=\'0 0 140 110\'><rect fill=\'%23f1f3f5\' width=\'140\' height=\'110\'/><text fill=\'%23868e96\' font-family=\'sans-serif\' font-size=\'11\' dy=\'4\' font-weight=\'bold\' x=\'50%25\' y=\'50%25\' text-anchor=\'middle\'>Image Missing</text></svg>';">
                                </a>
                                <div class="text-truncate fw-semibold text-secondary" style="font-size: 12px;" title="{{ $cat }}">
                                    {{ ucwords(str_replace(['_', '-'], ' ', is_string($cat) ? (str_contains($cat, ':') ? explode(':', $cat)[1] : $cat) : 'Photo')) }}
                                </div>
                                <a href="{{ $photoUrl }}" target="_blank" class="btn btn-xs btn-outline-primary mt-1" style="font-size: 10px; padding: 2px 6px;">
                                    <i class="ti ti-external-link"></i> View
                                </a>
                            </div>
                        @endforeach
                    @endif
                    @if(!$hasMainPhotos)
                        <div class="p-3 bg-light rounded text-muted small w-100"><i class="ti ti-info-circle me-1"></i>No main business photos uploaded.</div>
                    @endif
                </div>

                <h6 class="fw-bold text-dark mb-3"><i class="ti ti-camera me-1 text-primary"></i>Work Photos</h6>
                <div class="d-flex flex-wrap gap-3">
                    @php
                        $hasWorkPhotos = false;
                    @endphp
                    @if($provider->work_photos && is_array($provider->work_photos) && count($provider->work_photos) > 0)
                        @foreach($provider->work_photos as $cat => $photos)
                            @php
                                $photoList = is_array($photos) ? $photos : [$photos];
                            @endphp
                            @foreach($photoList as $idx => $photo)
                                @php
                                    $photoPath = is_array($photo) ? ($photo['path'] ?? ($photo['url'] ?? '')) : $photo;
                                    if (empty($photoPath)) continue;
                                    $hasWorkPhotos = true;
                                    $photoUrl = $resolveMediaUrl($photoPath);
                                @endphp
                                <div class="border rounded p-2 text-center bg-white shadow-sm" style="width: 160px;">
                                    <a href="{{ $photoUrl }}" target="_blank" class="d-block mb-1">
                                        <img src="{{ $photoUrl }}" 
                                             alt="Work Photo" 
                                             class="rounded"
                                             style="width: 100%; height: 110px; object-fit: cover;"
                                             onerror="this.onerror=null; this.src='data:image/svg+xml;utf8,<svg xmlns=\'http://www.w3.org/2000/svg\' width=\'140\' height=\'110\' viewBox=\'0 0 140 110\'><rect fill=\'%23f1f3f5\' width=\'140\' height=\'110\'/><text fill=\'%23868e96\' font-family=\'sans-serif\' font-size=\'11\' dy=\'4\' font-weight=\'bold\' x=\'50%25\' y=\'50%25\' text-anchor=\'middle\'>Image Missing</text></svg>';">
                                    </a>
                                    <div class="text-truncate fw-semibold text-secondary" style="font-size: 12px;" title="{{ $cat }}">
                                        {{ ucwords(str_replace(['_', '-'], ' ', is_string($cat) ? (str_contains($cat, ':') ? explode(':', $cat)[1] : $cat) : 'Work')) }}
                                    </div>
                                    <a href="{{ $photoUrl }}" target="_blank" class="btn btn-xs btn-outline-primary mt-1" style="font-size: 10px; padding: 2px 6px;">
                                        <i class="ti ti-external-link"></i> View
                                    </a>
                                </div>
                            @endforeach
                        @endforeach
                    @endif
                    @if(!$hasWorkPhotos)
                        <div class="p-3 bg-light rounded text-muted small w-100"><i class="ti ti-info-circle me-1"></i>No work activity photos uploaded.</div>
                    @endif
                </div>
            </div>
        </div>
    </div>

    <!-- Uploaded Documents -->
    <div class="col-md-12">
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h5 class="card-title mb-0 fs-16"><i class="ti ti-file-certificate text-primary me-2"></i>Uploaded Verification Documents</h5>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Document Type</th>
                                <th>File Name / Path</th>
                                <th>Upload Date</th>
                                <th class="text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($provider->documents as $doc)
                            @php
                                $docPath = $doc->file_path;
                                $docUrl = $resolveMediaUrl($docPath);
                                $isImage = in_array(strtolower(pathinfo((string)$docPath, PATHINFO_EXTENSION)), ['jpg', 'jpeg', 'png', 'webp', 'gif']);
                            @endphp
                            <tr>
                                <td>{{ $loop->iteration }}</td>
                                <td class="fw-semibold text-dark">
                                    <i class="ti {{ $isImage ? 'ti-photo' : 'ti-file-text' }} text-primary me-1"></i>
                                    {{ ucwords(str_replace('_', ' ', $doc->document_type)) }}
                                    @if($doc->title && $doc->title !== $doc->document_type)
                                        <div class="small text-muted">{{ $doc->title }}</div>
                                    @endif
                                </td>
                                <td class="text-muted small">
                                    <div class="text-truncate" style="max-width: 280px;" title="{{ $doc->file_path }}">
                                        <code>{{ $doc->original_filename ?: basename($doc->file_path) }}</code>
                                    </div>
                                </td>
                                <td class="text-muted small">{{ $doc->created_at ? $doc->created_at->format('d M Y, h:i A') : 'N/A' }}</td>
                                <td class="text-end">
                                    <a href="{{ $docUrl }}" target="_blank" class="btn btn-sm btn-outline-primary">
                                        <i class="ti ti-external-link me-1"></i>View Document
                                    </a>
                                </td>
                            </tr>
                            @empty
                            <tr>
                                <td colspan="5" class="text-center py-4 text-muted">No verification documents uploaded.</td>
                            </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    document.getElementById('status-select').addEventListener('change', function() {
        var reasonContainer = document.getElementById('rejection-reason-container');
        if (this.value === 'REJECTED' || this.value === 'SUSPENDED') {
            reasonContainer.style.display = 'block';
        } else {
            reasonContainer.style.display = 'none';
        }
    });
</script>
@endsection
