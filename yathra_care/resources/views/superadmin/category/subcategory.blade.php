@extends('superadmin.layout')

@section('content')
    <div class="subcategory-container">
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
                <h1 class="page-title">SUBCATEGORY MANAGEMENT</h1>
                <p class="page-subtitle">Manage your subcategory</p>
            </div>
            <div>
                <button type="button" class="btn-theme-primary" data-bs-toggle="modal" data-bs-target="#addSubcategoryModal">
                    <i class="fa-solid fa-plus me-1"></i>
                    Add New Subcategory
                </button>
            </div>
        </div>

        <!-- Table Card -->
        <div class="card-custom mb-4">
            <div class="p-3 border-bottom bg-white d-flex align-items-center justify-content-between flex-wrap gap-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="fa-solid fa-list-ul text-primary"></i>
                    <span class="fw-bold text-uppercase text-dark" style="font-size: 1rem; letter-spacing: 0.04em;">Subcategory List</span>
                </div>
                <!-- Search Bar placed just above the table -->
                <form action="{{ route('subcategory.index') }}" method="GET" class="custom-search-bar">
                    <input type="text" name="search" class="search-input" placeholder="Search subcategories..." value="{{ request('search') }}" autocomplete="off">
                    <button type="submit" class="search-btn" title="Search">
                        <i class="fa-solid fa-magnifying-glass"></i>
                    </button>
                    @if(request('search'))
                        <a href="{{ route('subcategory.index') }}" class="clear-btn" title="Clear search">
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
                <table class="data-table" id="subcategoryTable">
                    <thead>
                        <tr>
                            <th style="width: 70px;">S.No</th>
                            <th>Subcategory Name</th>
                            <th>Parent Category</th>
                            <th>Slug</th>
                            <th>Description</th>
                            <th>Status</th>
                            <th style="width: 100px; text-align: center;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($subcategories as $subcategory)
                            <tr>
                                <td>{{ $subcategories->firstItem() ? $subcategories->firstItem() + $loop->index : $loop->iteration }}</td>
                                <td>{{ $subcategory->name }}</td>
                                <td>
                                    <span class="category-pill">
                                        <i class="fa-solid fa-tag me-1" style="font-size: 0.75rem;"></i>{{ $subcategory->category->name ?? 'N/A' }}
                                    </span>
                                </td>
                                <td>{{ $subcategory->slug }}</td>
                                <td>
                                    <span class="text-truncate d-inline-block" style="max-width: 200px;" title="{{ $subcategory->description }}">
                                        {{ $subcategory->description ?? 'No description provided' }}
                                    </span>
                                </td>
                                <td>
                                    @if($subcategory->status == 1)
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
                                        <button type="button" class="btn-action edit-btn" data-id="{{ $subcategory->id }}" title="Edit Subcategory">
                                            <i class="fa-solid fa-pen-to-square"></i>
                                        </button>
                                        <form action="{{ route('subcategory.delete', $subcategory->id) }}" method="POST" class="d-inline delete-form" data-confirm="Are you sure you want to delete this subcategory?">
                                            @csrf
                                            <button type="submit" class="btn-action delete" title="Delete Subcategory">
                                                <i class="fa-solid fa-trash-can"></i>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr class="empty-row">
                                <td colspan="7" class="text-center py-4 text-muted">
                                    <i class="fa-solid fa-box-open fs-3 d-block mb-2"></i>
                                    No subcategories available. Click <strong>Add New Subcategory</strong> to create one.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
            @if($subcategories->hasPages())
                <div class="pagination-container d-flex justify-content-between align-items-center border-top flex-wrap gap-2">
                    <div class="small text-muted fw-medium">
                        Showing {{ $subcategories->firstItem() ?? 0 }} to {{ $subcategories->lastItem() ?? 0 }} of {{ $subcategories->total() }} entries
                    </div>
                    <div>
                        {{ $subcategories->appends(request()->query())->links('pagination::bootstrap-5') }}
                    </div>
                </div>
            @endif
        </div>
    </div>

    <!-- Add Subcategory Modal -->
    <div class="modal fade" id="addSubcategoryModal" tabindex="-1" aria-labelledby="addSubcategoryModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addSubcategoryModalLabel">Add Subcategory</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="{{ route('subcategory.store') }}" method="POST">
                    @csrf
                    <div class="modal-body py-3 px-4">
                        <div class="mb-3">
                            <label for="category_id" class="form-label">Parent Category <span class="text-danger">*</span></label>
                            <select class="form-select form-control-custom" id="category_id" name="category_id" required>
                                <option value="" disabled selected>Select Parent Category</option>
                                @foreach($categories as $cat)
                                    <option value="{{ $cat->id }}">{{ $cat->name }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="name" class="form-label">Subcategory Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control form-control-custom" id="name" name="name" maxlength="60" required placeholder="e.g. Engine Oil (max 60 chars)">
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
                        <button type="submit" class="btn-theme-primary">Save Subcategory</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit Subcategory Modal -->
    <div class="modal fade" id="editSubcategoryModal" tabindex="-1" aria-labelledby="editSubcategoryModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editSubcategoryModalLabel">Edit Subcategory</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form id="editSubcategoryForm" method="POST">
                    @csrf
                    <div class="modal-body py-3 px-4">
                        <div class="mb-3">
                            <label for="edit_category_id" class="form-label">Parent Category <span class="text-danger">*</span></label>
                            <select class="form-select form-control-custom" id="edit_category_id" name="category_id" required>
                                @foreach($categories as $cat)
                                    <option value="{{ $cat->id }}">{{ $cat->name }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="edit_name" class="form-label">Subcategory Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control form-control-custom" id="edit_name" name="name" maxlength="60" required placeholder="Subcategory Name (max 60 chars)">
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
                        <button type="submit" class="btn-theme-primary">Update Subcategory</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Javascript for AJAX Edit -->
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            // Edit Subcategory AJAX
            const editButtons = document.querySelectorAll('.edit-btn');
            const editModal = new bootstrap.Modal(document.getElementById('editSubcategoryModal'));
            const editForm = document.getElementById('editSubcategoryForm');
            const editCategoryId = document.getElementById('edit_category_id');
            const editName = document.getElementById('edit_name');
            const editStatus = document.getElementById('edit_status');
            const editDescription = document.getElementById('edit_description');

            editButtons.forEach(button => {
                button.addEventListener('click', function () {
                    const subcategoryId = this.getAttribute('data-id');
                    
                    fetch(`/superadmin/subcategory/${subcategoryId}/edit`)
                        .then(response => {
                            if (!response.ok) {
                                throw new Error('Network response was not ok');
                            }
                            return response.json();
                        })
                        .then(data => {
                            editCategoryId.value = data.category_id;
                            editName.value = data.name;
                            editStatus.value = data.status;
                            editDescription.value = data.description || '';
                            editForm.action = `/superadmin/subcategory/${subcategoryId}/update`;
                            editModal.show();
                        })
                        .catch(error => {
                            console.error('Error fetching subcategory data:', error);
                            alert('Could not fetch subcategory details. Please try again.');
                        });
                });
            });
        });
    </script>
@endsection
