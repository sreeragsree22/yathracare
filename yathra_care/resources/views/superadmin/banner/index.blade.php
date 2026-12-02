@extends('superadmin.layout')

@section('content')
    <div class="brand-container">
        <!-- Toast / Alerts -->
        @if(session('success'))
            <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm py-2 px-3 mb-3" role="alert" style="border-radius: 8px; background-color: var(--color-emerald-glow); color: var(--color-emerald); font-size: 0.825rem;">
                <div class="d-flex align-items-center">
                    <i class="fa-solid fa-circle-check me-2 fs-6"></i>
                    <div>
                        <strong>Success!</strong> {{ session('success') }}
                    </div>
                </div>
                <button type="button" class="btn-close shadow-none p-2" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        @endif

        @if($errors->any())
            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm py-2 px-3 mb-3" role="alert" style="border-radius: 8px; background-color: var(--color-rose-glow); color: var(--color-rose); font-size: 0.825rem;">
                <div class="d-flex align-items-center">
                    <i class="fa-solid fa-triangle-exclamation me-2 fs-6"></i>
                    <div>
                        <strong>Validation Error!</strong>
                        <ul class="mb-0 mt-1 ps-3">
                            @foreach($errors->all() as $error)
                                <li>{{ $error }}</li>
                            @endforeach
                        </ul>
                    </div>
                </div>
                <button type="button" class="btn-close shadow-none p-2" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        @endif

        <!-- Header -->
        <div class="page-header d-flex justify-content-between align-items-center mb-3">
            <div>
                <h1 class="page-title">SLIDER BANNERS & ADS</h1>
                <p class="page-subtitle">Manage promotional slider ads shown at the top of the User App</p>
            </div>
            <div>
                <button type="button" class="btn-theme-primary" data-bs-toggle="modal" data-bs-target="#addBannerModal">
                    <i class="fa-solid fa-plus me-1"></i>
                    Add New Banner / Ad
                </button>
            </div>
        </div>

        <!-- Table Card -->
        <div class="card-custom mb-4">
            <div class="p-3 border-bottom d-flex justify-content-between align-items-center flex-wrap gap-2">
                <form action="{{ route('banner.index') }}" method="GET" class="d-flex align-items-center gap-2">
                    <div class="input-group input-group-sm" style="width: 280px;">
                        <input type="text" name="search" class="form-control" placeholder="Search banner title or category..." value="{{ request('search') }}">
                        <button class="btn btn-outline-secondary" type="submit"><i class="ti ti-search"></i></button>
                    </div>
                    @if(request('search'))
                        <a href="{{ route('banner.index') }}" class="btn btn-sm btn-light">Clear</a>
                    @endif
                </form>
            </div>

            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th style="width: 60px;">#</th>
                            <th style="width: 120px;">Preview</th>
                            <th>Title & Subtitle</th>
                            <th>Action Target</th>
                            <th>Display Order</th>
                            <th>Status</th>
                            <th class="text-end" style="width: 120px;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($banners as $index => $banner)
                            <tr>
                                <td>{{ $banners->firstItem() + $index }}</td>
                                <td>
                                    <img src="{{ $banner->formatted_image_url }}" alt="Banner" class="rounded border" style="width: 100px; height: 50px; object-fit: cover;">
                                </td>
                                <td>
                                    <div class="fw-bold text-dark">{{ $banner->title }}</div>
                                    <small class="text-muted">{{ $banner->subtitle ?? 'No subtitle' }}</small>
                                </td>
                                <td>
                                    @if($banner->action_type === 'category')
                                        <span class="badge bg-primary">Category: {{ $banner->target_category }}</span>
                                    @elseif($banner->action_type === 'url')
                                        <span class="badge bg-info">URL: {{ Str::limit($banner->target_url, 30) }}</span>
                                    @else
                                        <span class="badge bg-secondary">Display Only</span>
                                    @endif
                                </td>
                                <td><span class="fw-semibold">{{ $banner->display_order }}</span></td>
                                <td>
                                    @if($banner->is_active)
                                        <span class="badge bg-success">Active</span>
                                    @else
                                        <span class="badge bg-danger">Inactive</span>
                                    @endif
                                </td>
                                <td class="text-end">
                                    <button class="btn btn-sm btn-outline-primary btn-edit" data-id="{{ $banner->id }}" data-bs-toggle="modal" data-bs-target="#editBannerModal">
                                        <i class="ti ti-edit"></i>
                                    </button>
                                    <form action="{{ route('banner.delete', $banner->id) }}" method="POST" class="d-inline" onsubmit="return confirm('Delete this banner ad?');">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline-danger"><i class="ti ti-trash"></i></button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="text-center py-4 text-muted">No banner ads configured yet.</td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <div class="p-3 border-top pagination-container">
                {{ $banners->withQueryString()->links() }}
            </div>
        </div>
    </div>

    <!-- Add Banner Modal -->
    <div class="modal fade" id="addBannerModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="{{ route('banner.store') }}" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-header">
                        <h5 class="modal-title">Create New Banner Ad</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Banner Title <span class="text-danger">*</span></label>
                            <input type="text" name="title" class="form-control" required placeholder="e.g. Monsoon Special 50% Off">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Subtitle / Description</label>
                            <input type="text" name="subtitle" class="form-control" placeholder="e.g. Free 40-point vehicle checkup at top garages">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Upload Banner Image</label>
                            <input type="file" name="image" class="form-control" accept="image/*">
                            <small class="text-muted">Recommended size: 800x400 px or 16:9 ratio (JPEG, PNG, WebP)</small>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Or Image URL</label>
                            <input type="text" name="image_url" class="form-control" placeholder="https://... or assets/images/...">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Action Click Type</label>
                            <select name="action_type" class="form-select" id="addActionType">
                                <option value="category">Open Service Category</option>
                                <option value="url">External Web Link</option>
                                <option value="none">Display Only</option>
                            </select>
                        </div>
                        <div class="mb-3" id="addTargetCategoryDiv">
                            <label class="form-label">Target Service Category</label>
                            <select name="target_category" class="form-select">
                                <option value="workshop">Workshop</option>
                                <option value="vehicle_care">Vehicle Care</option>
                                <option value="towing">Towing</option>
                                <option value="ev_charging">EV Charging</option>
                                <option value="pollution_check">Pollution Check</option>
                                <option value="service_station">Service Station</option>
                                <option value="ambulance">Ambulance</option>
                                <option value="fuel">Fuel</option>
                                <option value="mechanic">Mechanic</option>
                                <option value="rental">Rental</option>
                                <option value="driver">Driver</option>
                            </select>
                        </div>
                        <div class="mb-3 d-none" id="addTargetUrlDiv">
                            <label class="form-label">Target External URL</label>
                            <input type="url" name="target_url" class="form-control" placeholder="https://example.com/offer">
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Display Order</label>
                                <input type="number" name="display_order" class="form-control" value="0">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Status</label>
                                <select name="is_active" class="form-select">
                                    <option value="1">Active</option>
                                    <option value="0">Inactive</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-theme-primary">Save Banner Ad</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit Banner Modal -->
    <div class="modal fade" id="editBannerModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form id="editBannerForm" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-header">
                        <h5 class="modal-title">Edit Banner Ad</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Banner Title <span class="text-danger">*</span></label>
                            <input type="text" name="title" id="edit_title" class="form-control" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Subtitle / Description</label>
                            <input type="text" name="subtitle" id="edit_subtitle" class="form-control">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Replace Banner Image</label>
                            <input type="file" name="image" class="form-control" accept="image/*">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Or Image URL</label>
                            <input type="text" name="image_url" id="edit_image_url" class="form-control">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Action Click Type</label>
                            <select name="action_type" id="edit_action_type" class="form-select">
                                <option value="category">Open Service Category</option>
                                <option value="url">External Web Link</option>
                                <option value="none">Display Only</option>
                            </select>
                        </div>
                        <div class="mb-3" id="editTargetCategoryDiv">
                            <label class="form-label">Target Service Category</label>
                            <select name="target_category" id="edit_target_category" class="form-select">
                                <option value="workshop">Workshop</option>
                                <option value="vehicle_care">Vehicle Care</option>
                                <option value="towing">Towing</option>
                                <option value="ev_charging">EV Charging</option>
                                <option value="pollution_check">Pollution Check</option>
                                <option value="service_station">Service Station</option>
                                <option value="ambulance">Ambulance</option>
                                <option value="fuel">Fuel</option>
                                <option value="mechanic">Mechanic</option>
                                <option value="rental">Rental</option>
                                <option value="driver">Driver</option>
                            </select>
                        </div>
                        <div class="mb-3 d-none" id="editTargetUrlDiv">
                            <label class="form-label">Target External URL</label>
                            <input type="url" name="target_url" id="edit_target_url" class="form-control">
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Display Order</label>
                                <input type="number" name="display_order" id="edit_display_order" class="form-control">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Status</label>
                                <select name="is_active" id="edit_is_active" class="form-select">
                                    <option value="1">Active</option>
                                    <option value="0">Inactive</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-theme-primary">Update Banner Ad</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function () {
            const addAction = document.getElementById('addActionType');
            const addCatDiv = document.getElementById('addTargetCategoryDiv');
            const addUrlDiv = document.getElementById('addTargetUrlDiv');

            addAction.addEventListener('change', function () {
                if (this.value === 'category') {
                    addCatDiv.classList.remove('d-none');
                    addUrlDiv.classList.add('d-none');
                } else if (this.value === 'url') {
                    addCatDiv.classList.add('d-none');
                    addUrlDiv.classList.remove('d-none');
                } else {
                    addCatDiv.classList.add('d-none');
                    addUrlDiv.classList.add('d-none');
                }
            });

            const editAction = document.getElementById('edit_action_type');
            const editCatDiv = document.getElementById('editTargetCategoryDiv');
            const editUrlDiv = document.getElementById('editTargetUrlDiv');

            editAction.addEventListener('change', function () {
                if (this.value === 'category') {
                    editCatDiv.classList.remove('d-none');
                    editUrlDiv.classList.add('d-none');
                } else if (this.value === 'url') {
                    editCatDiv.classList.add('d-none');
                    editUrlDiv.classList.remove('d-none');
                } else {
                    editCatDiv.classList.add('d-none');
                    editUrlDiv.classList.add('d-none');
                }
            });

            document.querySelectorAll('.btn-edit').forEach(button => {
                button.addEventListener('click', function () {
                    const id = this.getAttribute('data-id');
                    fetch(`{{ url('superadmin/banner') }}/${id}/edit`)
                        .then(res => res.json())
                        .then(data => {
                            document.getElementById('editBannerForm').action = `{{ url('superadmin/banner') }}/${id}/update`;
                            document.getElementById('edit_title').value = data.title || '';
                            document.getElementById('edit_subtitle').value = data.subtitle || '';
                            document.getElementById('edit_image_url').value = data.image_url || '';
                            document.getElementById('edit_action_type').value = data.action_type || 'category';
                            document.getElementById('edit_target_category').value = data.target_category || 'workshop';
                            document.getElementById('edit_target_url').value = data.target_url || '';
                            document.getElementById('edit_display_order').value = data.display_order ?? 0;
                            document.getElementById('edit_is_active').value = data.is_active ? '1' : '0';

                            editAction.dispatchEvent(new Event('change'));
                        });
                });
            });
        });
    </script>
@endsection
