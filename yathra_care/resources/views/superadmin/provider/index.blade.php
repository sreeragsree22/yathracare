@extends('superadmin.layout')

@section('content')
<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h4 class="page-title mb-1">Providers Management</h4>
        <h6 class="text-muted mb-0">Manage registered providers, review verification details, assign business types, and view customer ratings</h6>
    </div>
    <div class="d-flex align-items-center gap-2">
        <span class="badge bg-primary fs-12 px-3 py-2">Total Providers: {{ $providers->total() }}</span>
        <button type="button" class="btn btn-primary d-inline-flex align-items-center" data-bs-toggle="modal" data-bs-target="#addProviderModal">
            <i class="ti ti-plus me-1"></i> Add Provider
        </button>
    </div>
</div>

@if(session('success'))
<div class="alert alert-success alert-dismissible fade show" role="alert">
    <i class="ti ti-check me-2"></i>{{ session('success') }}
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
</div>
@endif

@if($errors->any())
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <strong><i class="ti ti-alert-circle me-1"></i> Form Submission Error:</strong>
    <ul class="mb-0 mt-1 ps-3">
        @foreach($errors->all() as $error)
            <li>{{ $error }}</li>
        @endforeach
    </ul>
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
</div>
@endif

<!-- Search & Filter Card -->
<div class="card mb-4 border-0 shadow-sm">
    <div class="card-body p-3">
        <form method="GET" action="{{ route('provider.index') }}" class="row g-2 align-items-center">
            <div class="col-md-4">
                <div class="input-group">
                    <span class="input-group-text bg-light border-end-0"><i class="ti ti-search text-muted"></i></span>
                    <input type="text" name="search" class="form-control border-start-0 ps-0" placeholder="Search by ID, business, owner, or email..." value="{{ request('search') }}">
                </div>
            </div>
            <div class="col-md-3">
                <select name="business_type" class="form-select">
                    <option value="">-- All Business Types --</option>
                    @foreach($supportedBusinessTypes as $slug => $label)
                        <option value="{{ $slug }}" {{ request('business_type') == $slug ? 'selected' : '' }}>{{ $label }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-3">
                <select name="status" class="form-select">
                    <option value="">-- All Approval Statuses --</option>
                    <option value="UNDER_REVIEW" {{ request('status') == 'UNDER_REVIEW' ? 'selected' : '' }}>Under Review</option>
                    <option value="APPROVED" {{ request('status') == 'APPROVED' ? 'selected' : '' }}>Approved</option>
                    <option value="REJECTED" {{ request('status') == 'REJECTED' ? 'selected' : '' }}>Rejected</option>
                    <option value="SUSPENDED" {{ request('status') == 'SUSPENDED' ? 'selected' : '' }}>Suspended</option>
                    <option value="DRAFT" {{ request('status') == 'DRAFT' ? 'selected' : '' }}>Draft</option>
                </select>
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="ti ti-filter me-1"></i>Filter</button>
                @if(request()->hasAny(['search', 'business_type', 'status']))
                    <a href="{{ route('provider.index') }}" class="btn btn-light" title="Clear Filters"><i class="ti ti-rotate-2"></i></a>
                @endif
            </div>
        </form>
    </div>
</div>

<div class="card border-0 shadow-sm">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr>
                        <th style="width: 70px;">ID</th>
                        <th>Business & Contact</th>
                        <th>Owner & User</th>
                        <th>Assigned Business</th>
                        <th>Rating / 10</th>
                        <th>Status</th>
                        <th>Registered Date</th>
                        <th class="text-end" style="width: 140px;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($providers as $provider)
                    <tr>
                        <td>
                            <span class="fw-bold text-primary">#{{ $provider->id }}</span>
                        </td>
                        <td>
                            <div class="fw-semibold text-dark">{{ $provider->business_name ?? 'Not provided' }}</div>
                            <div class="text-muted small">
                                @if($provider->email)
                                    <i class="ti ti-mail me-1"></i>{{ $provider->email }}
                                @endif
                                @if($provider->contact_numbers && is_array($provider->contact_numbers) && count($provider->contact_numbers) > 0)
                                    <span class="ms-1"><i class="ti ti-phone me-1"></i>{{ implode(', ', $provider->contact_numbers) }}</span>
                                @endif
                            </div>
                        </td>
                        <td>
                            <div class="fw-semibold">{{ $provider->owner_name ?? 'Not provided' }}</div>
                            <small class="text-muted">Account: {{ $provider->user->name ?? 'N/A' }}</small>
                        </td>
                        <td>
                            @php
                                $assignments = $provider->businessAssignments;
                            @endphp
                            @if($assignments->count() > 0)
                                <div class="d-flex flex-wrap gap-1">
                                    @foreach($assignments as $assignment)
                                        <span class="badge bg-light text-dark border">
                                            {{ $supportedBusinessTypes[$assignment->business_type_slug] ?? ucwords(str_replace('_', ' ', $assignment->business_type_slug)) }}
                                        </span>
                                    @endforeach
                                </div>
                            @elseif($provider->business_types && is_array($provider->business_types) && count($provider->business_types) > 0)
                                <div class="d-flex flex-wrap gap-1">
                                    @foreach($provider->business_types as $bt)
                                        <span class="badge bg-light text-secondary border">
                                            {{ $supportedBusinessTypes[$bt] ?? ucwords(str_replace('_', ' ', $bt)) }}
                                        </span>
                                    @endforeach
                                </div>
                            @else
                                <span class="text-muted small italic">None Assigned</span>
                            @endif
                        </td>
                        <td>
                            @php
                                $avg = $provider->average_rating;
                                $reviewsCount = $provider->total_reviews;
                            @endphp
                            @if($avg !== null)
                                <div class="d-flex align-items-center gap-1">
                                    <span class="badge bg-warning text-dark fw-bold">
                                        <i class="ti ti-star-filled me-1"></i>{{ number_format($avg, 1) }} / 10
                                    </span>
                                    <small class="text-muted">({{ $reviewsCount }})</small>
                                </div>
                            @else
                                <span class="badge bg-light text-muted border">No reviews yet</span>
                            @endif
                        </td>
                        <td>
                            @if($provider->status == 'APPROVED')
                                <span class="badge bg-success-subtle text-success border border-success-subtle px-2 py-1"><i class="ti ti-circle-check me-1"></i>Approved</span>
                            @elseif($provider->status == 'REJECTED')
                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle px-2 py-1" title="{{ $provider->rejection_reason }}"><i class="ti ti-circle-x me-1"></i>Rejected</span>
                            @elseif($provider->status == 'UNDER_REVIEW')
                                <span class="badge bg-warning-subtle text-warning border border-warning-subtle px-2 py-1"><i class="ti ti-clock me-1"></i>Under Review</span>
                            @elseif($provider->status == 'SUSPENDED')
                                <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle px-2 py-1"><i class="ti ti-ban me-1"></i>Suspended</span>
                            @else
                                <span class="badge bg-light text-dark border px-2 py-1">{{ $provider->status }}</span>
                            @endif
                        </td>
                        <td>
                            <div class="small text-muted">{{ $provider->created_at ? $provider->created_at->format('d M Y') : 'N/A' }}</div>
                            <div class="text-muted" style="font-size: 11px;">{{ $provider->created_at ? $provider->created_at->format('h:i A') : '' }}</div>
                        </td>
                        <td class="text-end">
                            <div class="d-inline-flex gap-1">
                                <a href="{{ route('provider.show', $provider->id) }}" class="btn btn-sm btn-outline-primary" title="View Full Details">
                                    <i class="ti ti-eye"></i> Details
                                </a>
                            </div>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="8" class="text-center py-5 text-muted">
                            <i class="ti ti-search-off fs-32 d-block mb-2 text-muted"></i>
                            No providers match the search or filter criteria.
                        </td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if($providers->hasPages())
    <div class="card-footer bg-white d-flex justify-content-between align-items-center py-3">
        <div class="text-muted small">
            Showing {{ $providers->firstItem() }} to {{ $providers->lastItem() }} of {{ $providers->total() }} providers
        </div>
        <div>
            {{ $providers->links('pagination::bootstrap-5') }}
        </div>
    </div>
    @endif
</div>

<!-- Add Provider Modal -->
<div class="modal fade" id="addProviderModal" tabindex="-1" aria-labelledby="addProviderModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="{{ route('provider.store') }}" method="POST">
                @csrf
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title fw-bold text-white" id="addProviderModalLabel">
                        <i class="ti ti-user-plus me-2"></i>Add New Provider
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <p class="text-muted small mb-4">
                        Register a new provider by mobile number and assign business verticals/services. The provider can then immediately sign in via the Provider mobile app using OTP and access their assigned business.
                    </p>

                    <div class="row g-3">
                        <!-- Mobile Number (Required) -->
                        <div class="col-md-6">
                            <label class="form-label fw-semibold text-dark">Mobile Number <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text bg-light fw-semibold text-muted">+91</span>
                                <input type="text" name="mobile" class="form-control" placeholder="10-digit mobile number" required pattern="[0-9]{10}" maxlength="10" value="{{ old('mobile') }}">
                            </div>
                            <small class="text-muted">Must be 10 digits. Used for provider OTP authentication.</small>
                        </div>

                        <!-- Owner / Full Name -->
                        <div class="col-md-6">
                            <label class="form-label fw-semibold text-dark">Provider / Owner Name</label>
                            <input type="text" name="owner_name" class="form-control" placeholder="e.g. Ramesh Kumar" value="{{ old('owner_name') }}">
                        </div>

                        <!-- Business Name -->
                        <div class="col-md-6">
                            <label class="form-label fw-semibold text-dark">Business / Workshop Name</label>
                            <input type="text" name="business_name" class="form-control" placeholder="e.g. Yathra Care Auto Works" value="{{ old('business_name') }}">
                            <small class="text-muted">Can be completed by provider later during onboarding.</small>
                        </div>

                        <!-- Email Address -->
                        <div class="col-md-6">
                            <label class="form-label fw-semibold text-dark">Email Address</label>
                            <input type="email" name="email" class="form-control" placeholder="provider@example.com" value="{{ old('email') }}">
                        </div>

                        <!-- Approval Status -->
                        <div class="col-md-6">
                            <label class="form-label fw-semibold text-dark">Initial Status</label>
                            <select name="status" class="form-select">
                                <option value="UNDER_REVIEW" selected>Under Review (Requires document verification)</option>
                                <option value="DRAFT">Draft (Onboarding pending)</option>
                                <option value="APPROVED">Approved (Pre-approved)</option>
                            </select>
                        </div>

                        <!-- Primary Branch / Location Address -->
                        <div class="col-md-6">
                            <label class="form-label fw-semibold text-dark">Primary Address / Branch</label>
                            <input type="text" name="address" class="form-control" placeholder="e.g. 123 MG Road, Kochi" value="{{ old('address') }}">
                        </div>

                        <!-- Assign Business Types / Services -->
                        <div class="col-12 mt-3">
                            <label class="form-label fw-semibold text-dark d-block">
                                Assign Business Types / Services <span class="badge bg-light text-primary border ms-2">Multi-select</span>
                            </label>
                            <p class="text-muted small mb-2">Select the business services this provider is permitted to operate. The Provider app will only display the assigned verticals.</p>
                            
                            <div class="p-3 bg-light rounded border" style="max-height: 220px; overflow-y: auto;">
                                <div class="row g-2">
                                    @foreach($supportedBusinessTypes as $slug => $label)
                                    <div class="col-md-4 col-sm-6">
                                        <div class="form-check">
                                            <input class="form-check-input" type="checkbox" name="business_types[]" value="{{ $slug }}" id="type_{{ $slug }}">
                                            <label class="form-check-label text-dark fs-13" for="type_{{ $slug }}">
                                                {{ $label }}
                                            </label>
                                        </div>
                                    </div>
                                    @endforeach
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-primary px-4 fw-semibold">
                        <i class="ti ti-check me-1"></i> Save & Assign Provider
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection
