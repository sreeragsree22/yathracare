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
                <button type="button" class="btn-close shadow-none p-2" data-bs-dismiss="alert" aria-label="Close" style="filter: invert(36%) sepia(84%) saturate(753%) hue-rotate(119deg) brightness(97%) contrast(92%);"></button>
            </div>
        @endif

        @if($errors->any())
            <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm py-2 px-3 mb-3" role="alert" style="border-radius: 8px; background-color: var(--color-rose-glow); color: var(--color-rose); font-size: 0.825rem;">
                <div class="d-flex align-items-center">
                    <i class="fa-solid fa-triangle-exclamation me-2 fs-6"></i>
                    <div>
                        <strong>Validation Error!</strong> Please review the list:
                        <ul class="mb-0 mt-1 ps-3">
                            @foreach($errors->all() as $error)
                                <li>{{ $error }}</li>
                            @endforeach
                        </ul>
                    </div>
                </div>
                <button type="button" class="btn-close shadow-none p-2" data-bs-dismiss="alert" aria-label="Close" style="filter: invert(24%) sepia(91%) saturate(3015%) hue-rotate(338deg) brightness(96%) contrast(95%);"></button>
            </div>
        @endif

        <!-- Header -->
        <div class="page-header">
            <div>
                <h1 class="page-title">BRAND MANAGEMENT</h1>
                <p class="page-subtitle">Manage your brand</p>
            </div>
            <div>
                <button type="button" class="btn-theme-primary" data-bs-toggle="modal" data-bs-target="#addBrandModal">
                    <i class="fa-solid fa-plus me-1"></i>
                    Add New Brand
                </button>
            </div>
        </div>

        <!-- Table Card -->
        <div class="card-custom mb-4">
            <div class="p-3 border-bottom bg-white d-flex align-items-center justify-content-between flex-wrap gap-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="fa-solid fa-tags text-primary"></i>
                    <span class="fw-bold text-uppercase text-dark" style="font-size: 1rem; letter-spacing: 0.04em;">Brand List</span>
                    <span class="badge bg-light text-secondary border fw-semibold">{{ $brands->total() }}</span>
                </div>
                <!-- Category Filter + Search Bar placed just above the table -->
                <form action="{{ route('brand.index') }}" method="GET" class="d-flex align-items-center flex-wrap gap-2">
                    <select name="vehicle_category" class="form-select form-select-sm" style="width: 230px; height: 36px; border-radius: 8px; border-color: #cbd5e1; font-size: 0.8rem;" onchange="this.form.submit()">
                        <option value="">All Vehicle Categories</option>
                        @foreach($vehicleCategories as $cat)
                            <option value="{{ $cat }}" {{ ($selectedCategory ?? '') === $cat ? 'selected' : '' }}>{{ $cat }}</option>
                        @endforeach
                    </select>
                    <div class="custom-search-bar">
                        <input type="text" name="search" class="search-input" placeholder="Search brands..." value="{{ request('search') }}" autocomplete="off">
                        <button type="submit" class="search-btn" title="Search">
                            <i class="fa-solid fa-magnifying-glass"></i>
                        </button>
                        @if(request('search') || !empty($selectedCategory))
                            <a href="{{ route('brand.index') }}" class="clear-btn" title="Clear filters">
                                <i class="fa-solid fa-xmark"></i>
                            </a>
                        @else
                            <button type="button" class="clear-btn" title="Clear search" onclick="this.form.querySelector('.search-input').value='';">
                                <i class="fa-solid fa-xmark"></i>
                            </button>
                        @endif
                    </div>
                </form>
            </div>
            <div class="table-responsive">
                <table class="data-table" id="brandTable">
                    <thead>
                        <tr>
                            <th style="width: 70px;">S.No</th>
                            <th style="width: 80px;">Logo</th>
                            <th>Brand Name</th>
                            <th>Category</th>
                            <th>Slug</th>
                            <th>Description</th>
                            <th>Status</th>
                            <th style="width: 100px; text-align: center;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($brands as $brand)
                            <tr>
                                <td>{{ $brands->firstItem() ? $brands->firstItem() + $loop->index : $loop->iteration }}</td>
                                <td>
                                    @if($brand->logo && file_exists(public_path($brand->logo)))
                                        <img src="{{ asset($brand->logo) }}" alt="{{ $brand->name }}" class="img-thumbnail" style="width: 44px; height: 44px; object-fit: contain; border-radius: 6px; padding: 2px;">
                                    @else
                                        <div class="bg-light d-flex align-items-center justify-content-center border rounded" style="width: 44px; height: 44px; color: #94a3b8; font-size: 1.1rem;">
                                            <i class="fa-solid fa-image"></i>
                                        </div>
                                    @endif
                                </td>
                                <td class="fw-semibold text-dark">{{ $brand->name }}</td>
                                <td><span class="category-pill">{{ $brand->vehicle_category ?? 'Cars & SUVs' }}</span></td>
                                <td>{{ $brand->slug }}</td>
                                <td>
                                    <span class="text-truncate d-inline-block" style="max-width: 220px;" title="{{ $brand->description }}">
                                        {{ $brand->description ?? 'No description provided' }}
                                    </span>
                                </td>
                                <td>
                                    @if($brand->status == 1)
                                        <span class="status-badge active">
                                            <i class="fa-solid fa-circle-check"></i> Active
                                        </span>
                                    @else
                                        <span class="status-badge inactive">
                                            <i class="fa-solid fa-circle-minus"></i> Inactive
                                        </span>
                                    @endif
                                </td>
                                <td>
                                    <div class="action-btn-group justify-content-center">
                                        <button type="button" class="btn-action edit-btn" data-id="{{ $brand->id }}" title="Edit Brand">
                                            <i class="fa-solid fa-pen-to-square"></i>
                                        </button>
                                        <form action="{{ route('brand.delete', $brand->id) }}" method="POST" class="d-inline delete-form" data-confirm="Are you sure you want to delete this brand?">
                                            @csrf
                                            <button type="submit" class="btn-action delete" title="Delete Brand">
                                                <i class="fa-solid fa-trash-can"></i>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr class="empty-row">
                                <td colspan="8" class="text-center py-4 text-muted">
                                    <i class="fa-solid fa-tags fs-3 d-block mb-2"></i>
                                    No brands available. Click <strong>Add New Brand</strong> to create one.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
            @if($brands->hasPages())
                <div class="pagination-container d-flex justify-content-between align-items-center border-top flex-wrap gap-2">
                    <div class="small text-muted fw-medium">
                        Showing {{ $brands->firstItem() ?? 0 }} to {{ $brands->lastItem() ?? 0 }} of {{ $brands->total() }} entries
                    </div>
                    <div>
                        {{ $brands->appends(request()->query())->links('pagination::bootstrap-5') }}
                    </div>
                </div>
            @endif
        </div>
    </div>

    <!-- Add Brand Modal -->
    <div class="modal fade" id="addBrandModal" tabindex="-1" aria-labelledby="addBrandModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addBrandModalLabel">Add Brand</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="{{ route('brand.store') }}" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-body py-3 px-4">
                        <div class="mb-3">
                            <label for="name" class="form-label">Brand Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control form-control-custom" id="name" name="name" maxlength="60" required placeholder="e.g. Bosch, Yamaha (max 60 chars)">
                        </div>
                        <div class="mb-3">
                            <label for="vehicle_category" class="form-label">Vehicle Category <span class="text-danger">*</span></label>
                            <select class="form-select form-control-custom" id="vehicle_category" name="vehicle_category" required>
                                @foreach($vehicleCategories as $cat)
                                    <option value="{{ $cat }}" {{ ($selectedCategory ?? '') === $cat ? 'selected' : '' }}>{{ $cat }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="logo" class="form-label">Brand Logo</label>
                            <input type="file" class="form-control form-control-custom" id="logo" name="logo" accept="image/*" onchange="previewAddLogo(this)">
                            <div class="mt-2 d-none" id="addLogoPreviewContainer">
                                <img id="addLogoPreview" src="#" alt="Logo Preview" class="img-thumbnail" style="max-height: 70px; object-fit: contain;">
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="status" class="form-label">Status</label>
                            <select class="form-select form-control-custom" id="status" name="status">
                                <option value="1">Active</option>
                                <option value="0">Inactive</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="description" class="form-label">Description</label>
                            <textarea class="form-control form-control-custom" id="description" name="description" rows="2" maxlength="120" placeholder="Optional details (max 120 chars)..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-light btn-cancel-custom fw-semibold text-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn-theme-primary">Save Brand</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit Brand Modal -->
    <div class="modal fade" id="editBrandModal" tabindex="-1" aria-labelledby="editBrandModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editBrandModalLabel">Edit Brand</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form id="editBrandForm" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-body py-3 px-4">
                        <div class="mb-3">
                            <label for="edit_name" class="form-label">Brand Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control form-control-custom" id="edit_name" name="name" maxlength="60" required placeholder="Brand Name (max 60 chars)">
                        </div>
                        <div class="mb-3">
                            <label for="edit_vehicle_category" class="form-label">Vehicle Category <span class="text-danger">*</span></label>
                            <select class="form-select form-control-custom" id="edit_vehicle_category" name="vehicle_category" required>
                                @foreach($vehicleCategories as $cat)
                                    <option value="{{ $cat }}">{{ $cat }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="edit_logo" class="form-label">Brand Logo</label>
                            <input type="file" class="form-control form-control-custom" id="edit_logo" name="logo" accept="image/*" onchange="previewEditLogo(this)">
                            <div class="mt-2" id="editLogoPreviewContainer">
                                <span class="text-muted small d-block mb-1">Current Logo:</span>
                                <div id="editLogoWrapper">
                                    <img id="editLogoPreview" src="#" alt="Brand Logo" class="img-thumbnail" style="max-height: 70px; object-fit: contain;">
                                </div>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="edit_status" class="form-label">Status</label>
                            <select class="form-select form-control-custom" id="edit_status" name="status">
                                <option value="1">Active</option>
                                <option value="0">Inactive</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="edit_description" class="form-label">Description</label>
                            <textarea class="form-control form-control-custom" id="edit_description" name="description" rows="2" maxlength="120" placeholder="Description (max 120 chars)..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-light btn-cancel-custom fw-semibold text-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn-theme-primary">Update Brand</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Javascript for AJAX Edit and File Previews -->
    <script>
        function previewAddLogo(input) {
            const container = document.getElementById('addLogoPreviewContainer');
            const preview = document.getElementById('addLogoPreview');
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    container.classList.remove('d-none');
                }
                reader.readAsDataURL(input.files[0]);
            } else {
                container.classList.add('d-none');
            }
        }

        function previewEditLogo(input) {
            const preview = document.getElementById('editLogoPreview');
            const wrapper = document.getElementById('editLogoWrapper');
            if (input.files && input.files[0]) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    preview.classList.remove('d-none');
                }
                reader.readAsDataURL(input.files[0]);
            }
        }

        document.addEventListener('DOMContentLoaded', function () {
            const editButtons = document.querySelectorAll('.edit-btn');
            const editModal = new bootstrap.Modal(document.getElementById('editBrandModal'));
            const editForm = document.getElementById('editBrandForm');
            const editName = document.getElementById('edit_name');
            const editVehicleCategory = document.getElementById('edit_vehicle_category');
            const editStatus = document.getElementById('edit_status');
            const editDescription = document.getElementById('edit_description');
            const editLogoPreview = document.getElementById('editLogoPreview');
            const editLogoWrapper = document.getElementById('editLogoWrapper');
            const baseUrl = "{{ rtrim(url('/'), '/') }}";
            const assetBase = "{{ rtrim(asset(''), '/') }}";

            editButtons.forEach(button => {
                button.addEventListener('click', function () {
                    const brandId = this.getAttribute('data-id');
                    
                    fetch(`${baseUrl}/superadmin/brand/${brandId}/edit`)
                        .then(response => {
                            if (!response.ok) {
                                throw new Error('Network response was not ok');
                            }
                            return response.json();
                        })
                        .then(data => {
                            editName.value = data.name;
                            if (editVehicleCategory) {
                                editVehicleCategory.value = data.vehicle_category || 'Cars & SUVs';
                            }
                            editStatus.value = data.status;
                            editDescription.value = data.description || '';
                            
                            if (data.logo) {
                                const logoSrc = data.logo.startsWith('http') ? data.logo : `${assetBase}/${data.logo.replace(/^\/+/, '')}`;
                                editLogoWrapper.innerHTML = `<img id="editLogoPreview" src="${logoSrc}" alt="Brand Logo" class="img-thumbnail" style="max-height: 70px; object-fit: contain;">`;
                            } else {
                                editLogoWrapper.innerHTML = `<span class="text-muted fst-italic small">No logo uploaded</span>`;
                            }

                            editForm.action = `${baseUrl}/superadmin/brand/${brandId}/update`;
                            editModal.show();
                        })
                        .catch(error => {
                            console.error('Error fetching brand data:', error);
                            alert('Could not fetch brand details. Please try again.');
                        });
                });
            });
        });
    </script>
@endsection
