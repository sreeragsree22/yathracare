@extends('superadmin.layout')

@section('content')
    <div class="vehicle-type-container">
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
                <h1 class="page-title">VEHICLE TYPE MANAGEMENT</h1>
                <p class="page-subtitle">Manage your vehicle types</p>
            </div>
            <div>
                <button type="button" class="btn-theme-primary" data-bs-toggle="modal" data-bs-target="#addVehicleTypeModal">
                    <i class="fa-solid fa-plus me-1"></i>
                    Add New Vehicle Type
                </button>
            </div>
        </div>

        <!-- Table Card -->
        <div class="card-custom mb-4">
            <div class="p-3 border-bottom bg-white d-flex align-items-center justify-content-between flex-wrap gap-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="fa-solid fa-car text-primary"></i>
                    <span class="fw-bold text-uppercase text-dark" style="font-size: 1rem; letter-spacing: 0.04em;">Vehicle Type List</span>
                </div>
                <!-- Search Bar placed just above the table -->
                <form action="{{ route('vehicle-type.index') }}" method="GET" class="custom-search-bar">
                    <input type="text" name="search" class="search-input" placeholder="Search vehicle types..." value="{{ request('search') }}" autocomplete="off">
                    <button type="submit" class="search-btn" title="Search">
                        <i class="fa-solid fa-magnifying-glass"></i>
                    </button>
                    @if(request('search'))
                        <a href="{{ route('vehicle-type.index') }}" class="clear-btn" title="Clear search">
                            <i class="fa-solid fa-xmark"></i>
                        </a>
                    @else
                        <button type="button" class="clear-btn" title="Clear search" onclick="this.form.querySelector('.search-input').value='';">
                            <i class="fa-solid fa-xmark"></i>
                        </button>
                    @endif
                </form>
            </div>
            <div class="table-responsive">
                <table class="data-table" id="vehicleTypeTable">
                    <thead>
                        <tr>
                            <th style="width: 70px;">S.No</th>
                            <th style="width: 80px;">Image</th>
                            <th>Vehicle Type Name</th>
                            <th>Slug</th>
                            <th>Description</th>
                            <th>Status</th>
                            <th style="width: 100px; text-align: center;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($vehicleTypes as $vehicleType)
                            <tr>
                                <td>{{ $vehicleTypes->firstItem() ? $vehicleTypes->firstItem() + $loop->index : $loop->iteration }}</td>
                                <td>
                                    @if($vehicleType->image && file_exists(public_path($vehicleType->image)))
                                        <img src="{{ asset($vehicleType->image) }}" alt="{{ $vehicleType->name }}" class="img-thumbnail" style="width: 44px; height: 44px; object-fit: contain; border-radius: 6px; padding: 2px;">
                                    @else
                                        <div class="bg-light d-flex align-items-center justify-content-center border rounded" style="width: 44px; height: 44px; color: #94a3b8; font-size: 1.1rem;">
                                            <i class="fa-solid fa-car"></i>
                                        </div>
                                    @endif
                                </td>
                                <td class="fw-semibold text-dark">{{ $vehicleType->name }}</td>
                                <td>{{ $vehicleType->slug }}</td>
                                <td>
                                    <span class="text-truncate d-inline-block" style="max-width: 250px;" title="{{ $vehicleType->description }}">
                                        {{ $vehicleType->description ?? 'No description provided' }}
                                    </span>
                                </td>
                                <td>
                                    @if($vehicleType->status == 1)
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
                                        <button type="button" class="btn-action edit-btn" data-id="{{ $vehicleType->id }}" title="Edit Vehicle Type">
                                            <i class="fa-solid fa-pen-to-square"></i>
                                        </button>
                                        <form action="{{ route('vehicle-type.delete', $vehicleType->id) }}" method="POST" class="d-inline delete-form" data-confirm="Are you sure you want to delete this vehicle type?">
                                            @csrf
                                            <button type="submit" class="btn-action delete" title="Delete Vehicle Type">
                                                <i class="fa-solid fa-trash-can"></i>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr class="empty-row">
                                <td colspan="7" class="text-center py-4 text-muted">
                                    <i class="fa-solid fa-car fs-3 d-block mb-2"></i>
                                    No vehicle types available. Click <strong>Add New Vehicle Type</strong> to create one.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
            @if($vehicleTypes->hasPages())
                <div class="pagination-container d-flex justify-content-between align-items-center border-top flex-wrap gap-2">
                    <div class="small text-muted fw-medium">
                        Showing {{ $vehicleTypes->firstItem() ?? 0 }} to {{ $vehicleTypes->lastItem() ?? 0 }} of {{ $vehicleTypes->total() }} entries
                    </div>
                    <div>
                        {{ $vehicleTypes->appends(request()->query())->links('pagination::bootstrap-5') }}
                    </div>
                </div>
            @endif
        </div>
    </div>

    <!-- Add Vehicle Type Modal -->
    <div class="modal fade" id="addVehicleTypeModal" tabindex="-1" aria-labelledby="addVehicleTypeModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addVehicleTypeModalLabel">Add Vehicle Type</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="{{ route('vehicle-type.store') }}" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-body py-3 px-4">
                        <div class="mb-3">
                            <label for="name" class="form-label">Vehicle Type Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control form-control-custom" id="name" name="name" maxlength="100" required placeholder="e.g. Cars & SUVs, Motorcycles & Scooters">
                        </div>
                        <div class="mb-3">
                            <label for="image" class="form-label">Vehicle Type Image</label>
                            <input type="file" class="form-control form-control-custom" id="image" name="image" accept="image/*" onchange="previewAddImage(this)">
                            <div class="mt-2 d-none" id="addImagePreviewContainer">
                                <img id="addImagePreview" src="#" alt="Image Preview" class="img-thumbnail" style="max-height: 70px; object-fit: contain;">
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
                        <button type="submit" class="btn-theme-primary">Save Vehicle Type</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit Vehicle Type Modal -->
    <div class="modal fade" id="editVehicleTypeModal" tabindex="-1" aria-labelledby="editVehicleTypeModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editVehicleTypeModalLabel">Edit Vehicle Type</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form id="editVehicleTypeForm" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-body py-3 px-4">
                        <div class="mb-3">
                            <label for="edit_name" class="form-label">Vehicle Type Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control form-control-custom" id="edit_name" name="name" maxlength="100" required placeholder="Vehicle Type Name">
                        </div>
                        <div class="mb-3">
                            <label for="edit_image" class="form-label">Vehicle Type Image</label>
                            <input type="file" class="form-control form-control-custom" id="edit_image" name="image" accept="image/*" onchange="previewEditImage(this)">
                            <div class="mt-2" id="editImagePreviewContainer">
                                <span class="text-muted small d-block mb-1">Current Image:</span>
                                <div id="editImageWrapper">
                                    <img id="editImagePreview" src="#" alt="Vehicle Type Image" class="img-thumbnail" style="max-height: 70px; object-fit: contain;">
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
                        <button type="submit" class="btn-theme-primary">Update Vehicle Type</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Javascript for AJAX Edit and Image Previews -->
    <script>
        function previewAddImage(input) {
            const container = document.getElementById('addImagePreviewContainer');
            const preview = document.getElementById('addImagePreview');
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

        function previewEditImage(input) {
            const preview = document.getElementById('editImagePreview');
            const wrapper = document.getElementById('editImageWrapper');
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
            const editModal = new bootstrap.Modal(document.getElementById('editVehicleTypeModal'));
            const editForm = document.getElementById('editVehicleTypeForm');
            const editName = document.getElementById('edit_name');
            const editStatus = document.getElementById('edit_status');
            const editDescription = document.getElementById('edit_description');
            const editImagePreview = document.getElementById('editImagePreview');
            const editImageWrapper = document.getElementById('editImageWrapper');
            const baseUrl = "{{ rtrim(url('/'), '/') }}";
            const assetBase = "{{ rtrim(asset(''), '/') }}";

            editButtons.forEach(button => {
                button.addEventListener('click', function () {
                    const vehicleTypeId = this.getAttribute('data-id');
                    
                    fetch(`${baseUrl}/superadmin/vehicle-type/${vehicleTypeId}/edit`)
                        .then(response => {
                            if (!response.ok) {
                                throw new Error('Network response was not ok');
                            }
                            return response.json();
                        })
                        .then(data => {
                            editName.value = data.name;
                            editStatus.value = data.status;
                            editDescription.value = data.description || '';
                            
                            if (data.image) {
                                const imgSrc = data.image.startsWith('http') ? data.image : `${assetBase}/${data.image.replace(/^\/+/, '')}`;
                                editImageWrapper.innerHTML = `<img id="editImagePreview" src="${imgSrc}" alt="Vehicle Type Image" class="img-thumbnail" style="max-height: 70px; object-fit: contain;">`;
                            } else {
                                editImageWrapper.innerHTML = `<span class="text-muted fst-italic small">No image uploaded</span>`;
                            }

                            editForm.action = `${baseUrl}/superadmin/vehicle-type/${vehicleTypeId}/update`;
                            editModal.show();
                        })
                        .catch(error => {
                            console.error('Error fetching vehicle type data:', error);
                            alert('Could not fetch vehicle type details. Please try again.');
                        });
                });
            });
        });
    </script>
@endsection
