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
                <h1 class="page-title">DEMO VIDEOS MANAGEMENT</h1>
                <p class="page-subtitle">Manage tutorial, guide and promotional videos uploaded exclusively by Super Admin for the User App</p>
            </div>
            <div>
                <button type="button" class="btn-theme-primary" data-bs-toggle="modal" data-bs-target="#addVideoModal">
                    <i class="fa-solid fa-plus me-1"></i>
                    Add New Demo Video
                </button>
            </div>
        </div>

        <!-- Table Card -->
        <div class="card-custom mb-4">
            <div class="p-3 border-bottom d-flex justify-content-between align-items-center flex-wrap gap-2">
                <form action="{{ route('demo-video.index') }}" method="GET" class="d-flex align-items-center gap-2">
                    <div class="input-group input-group-sm" style="width: 280px;">
                        <input type="text" name="search" class="form-control" placeholder="Search title or description..." value="{{ request('search') }}">
                        <button class="btn btn-outline-secondary" type="submit"><i class="ti ti-search"></i></button>
                    </div>
                    @if(request('search'))
                        <a href="{{ route('demo-video.index') }}" class="btn btn-sm btn-light">Clear</a>
                    @endif
                </form>
            </div>

            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th style="width: 60px;">#</th>
                            <th style="width: 120px;">Thumbnail</th>
                            <th>Title & Description</th>
                            <th>Video Source / Duration</th>
                            <th>Display Order</th>
                            <th>Status</th>
                            <th class="text-end" style="width: 120px;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($videos as $index => $video)
                            <tr>
                                <td>{{ $videos->firstItem() + $index }}</td>
                                <td>
                                    <img src="{{ $video->formatted_thumbnail_url }}" alt="Thumbnail" class="rounded border" style="width: 100px; height: 55px; object-fit: cover;">
                                </td>
                                <td>
                                    <div class="fw-bold text-dark">{{ $video->title }}</div>
                                    <small class="text-muted">{{ Str::limit($video->description, 70) ?? 'No description' }}</small>
                                </td>
                                <td>
                                    <div class="d-flex flex-column gap-1">
                                        <a href="{{ $video->formatted_video_url }}" target="_blank" class="text-primary text-decoration-underline" style="font-size: 0.8rem;">
                                            <i class="ti ti-player-play me-1"></i>Watch Video
                                        </a>
                                        <small class="text-muted"><i class="ti ti-clock me-1"></i>{{ $video->duration_seconds }} seconds</small>
                                    </div>
                                </td>
                                <td><span class="fw-semibold">{{ $video->display_order }}</span></td>
                                <td>
                                    @if($video->is_active)
                                        <span class="badge bg-success">Active</span>
                                    @else
                                        <span class="badge bg-danger">Inactive</span>
                                    @endif
                                </td>
                                <td class="text-end">
                                    <button class="btn btn-sm btn-outline-primary btn-edit-video" data-id="{{ $video->id }}" data-bs-toggle="modal" data-bs-target="#editVideoModal">
                                        <i class="ti ti-edit"></i>
                                    </button>
                                    <form action="{{ route('demo-video.delete', $video->id) }}" method="POST" class="d-inline" onsubmit="return confirm('Delete this demo video?');">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline-danger"><i class="ti ti-trash"></i></button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="text-center py-4 text-muted">No demo videos uploaded yet.</td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <div class="p-3 border-top pagination-container">
                {{ $videos->withQueryString()->links() }}
            </div>
        </div>
    </div>

    <!-- Add Video Modal -->
    <div class="modal fade" id="addVideoModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="{{ route('demo-video.store') }}" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-header">
                        <h5 class="modal-title">Upload New Demo Video</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Video Title <span class="text-danger">*</span></label>
                            <input type="text" name="title" class="form-control" required placeholder="e.g. How to book a mechanic">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Description</label>
                            <textarea name="description" class="form-control" rows="2" placeholder="Brief explanation of the demo video..."></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Upload Video File (.mp4, .webm, max 50MB)</label>
                            <input type="file" name="video_file" class="form-control" accept="video/mp4,video/webm">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Or Direct Video URL</label>
                            <input type="text" name="video_url" class="form-control" placeholder="https://relaxplzz.com/yatracare/... or YouTube / CDN URL">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Upload Video Thumbnail Image</label>
                            <input type="file" name="thumbnail_file" class="form-control" accept="image/*">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Or Thumbnail URL</label>
                            <input type="text" name="thumbnail_url" class="form-control" placeholder="https://...">
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Duration (secs)</label>
                                <input type="number" name="duration_seconds" class="form-control" value="60">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Order</label>
                                <input type="number" name="display_order" class="form-control" value="0">
                            </div>
                            <div class="col-md-4 mb-3">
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
                        <button type="submit" class="btn btn-theme-primary">Upload & Publish</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit Video Modal -->
    <div class="modal fade" id="editVideoModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form id="editVideoForm" method="POST" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-header">
                        <h5 class="modal-title">Edit Demo Video</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Video Title <span class="text-danger">*</span></label>
                            <input type="text" name="title" id="edit_video_title" class="form-control" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Description</label>
                            <textarea name="description" id="edit_video_description" class="form-control" rows="2"></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Replace Video File (.mp4, .webm)</label>
                            <input type="file" name="video_file" class="form-control" accept="video/mp4,video/webm">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Or Video URL</label>
                            <input type="text" name="video_url" id="edit_video_url" class="form-control">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Replace Thumbnail</label>
                            <input type="file" name="thumbnail_file" class="form-control" accept="image/*">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Or Thumbnail URL</label>
                            <input type="text" name="thumbnail_url" id="edit_thumbnail_url" class="form-control">
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Duration (secs)</label>
                                <input type="number" name="duration_seconds" id="edit_duration_seconds" class="form-control">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Order</label>
                                <input type="number" name="display_order" id="edit_video_display_order" class="form-control">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Status</label>
                                <select name="is_active" id="edit_video_is_active" class="form-select">
                                    <option value="1">Active</option>
                                    <option value="0">Inactive</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-theme-primary">Update Demo Video</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function () {
            document.querySelectorAll('.btn-edit-video').forEach(button => {
                button.addEventListener('click', function () {
                    const id = this.getAttribute('data-id');
                    fetch(`{{ url('superadmin/demo-video') }}/${id}/edit`)
                        .then(res => res.json())
                        .then(data => {
                            document.getElementById('editVideoForm').action = `{{ url('superadmin/demo-video') }}/${id}/update`;
                            document.getElementById('edit_video_title').value = data.title || '';
                            document.getElementById('edit_video_description').value = data.description || '';
                            document.getElementById('edit_video_url').value = data.video_url || '';
                            document.getElementById('edit_thumbnail_url').value = data.thumbnail_url || '';
                            document.getElementById('edit_duration_seconds').value = data.duration_seconds ?? 60;
                            document.getElementById('edit_video_display_order').value = data.display_order ?? 0;
                            document.getElementById('edit_video_is_active').value = data.is_active ? '1' : '0';
                        });
                });
            });
        });
    </script>
@endsection
