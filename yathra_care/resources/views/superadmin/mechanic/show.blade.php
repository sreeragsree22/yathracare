@extends('superadmin.layout')

@section('content')
<div class="page-header">
    <div class="add-item d-flex">
        <div class="page-title">
            <h4>Mechanic Details</h4>
            <h6>Review mechanic application and update status</h6>
        </div>
    </div>
    <ul class="table-top-head">
        <li>
            <a href="{{ route('mechanic.index') }}" class="btn btn-secondary">Back to List</a>
        </li>
    </ul>
</div>

@if(session('success'))
<div class="alert alert-success">
    {{ session('success') }}
</div>
@endif

<div class="row">
    <!-- Mechanic Info -->
    <div class="col-md-6">
        <div class="card">
            <div class="card-header">
                <h5 class="card-title">Personal Information</h5>
            </div>
            <div class="card-body">
                <p><strong>Full Name:</strong> {{ $mechanic->full_name }}</p>
                <p><strong>Mobile Number:</strong> {{ $mechanic->mobile_number }}</p>
                <p><strong>WhatsApp Number:</strong> {{ $mechanic->whatsapp_number ?? $mechanic->mobile_number }}</p>
                <p><strong>Email Address:</strong> {{ $mechanic->email_address ?? 'N/A' }}</p>
                <p><strong>Gender:</strong> {{ $mechanic->gender ?? 'N/A' }}</p>
                <p><strong>ID Number (Aadhar/License):</strong> {{ $mechanic->id_number ?? 'N/A' }}</p>
                <p><strong>Address:</strong> {{ $mechanic->address ?? 'N/A' }}</p>
                <p><strong>Work Area Name:</strong> {{ $mechanic->work_area_name ?? 'N/A' }}</p>
                <p><strong>Location Coordinates:</strong> 
                    @if($mechanic->latitude && $mechanic->longitude)
                        {{ $mechanic->latitude }}, {{ $mechanic->longitude }}
                    @else
                        N/A
                    @endif
                </p>
                <p><strong>Languages:</strong> 
                    @if(is_array($mechanic->languages))
                        {{ implode(', ', $mechanic->languages) }}
                    @else
                        N/A
                    @endif
                </p>
                <p><strong>Owns a Vehicle:</strong> {{ $mechanic->owns_vehicle ? 'Yes' : 'No' }}</p>
                <p><strong>About Me:</strong> {{ $mechanic->about_me ?? 'N/A' }}</p>
                @if($mechanic->specialization_data)
                <p><strong>Specializations:</strong> 
                    @if(isset($mechanic->specialization_data['primary_specializations']))
                        {{ implode(', ', (array)$mechanic->specialization_data['primary_specializations']) }}
                    @else
                        N/A
                    @endif
                </p>
                @endif
                <p><strong>Status:</strong> 
                    <span class="badge bg-primary">{{ $mechanic->status }}</span>
                </p>
            </div>
        </div>
    </div>

    <!-- Update Status -->
    <div class="col-md-6">
        <div class="card">
            <div class="card-header">
                <h5 class="card-title">Update Status</h5>
            </div>
            <div class="card-body">
                <form action="{{ route('mechanic.status.update', $mechanic->id) }}" method="POST">
                    @csrf
                    <div class="mb-3">
                        <label class="form-label">Status</label>
                        <select name="status" class="form-select" id="status-select">
                            <option value="UNDER_REVIEW" {{ $mechanic->status == 'UNDER_REVIEW' ? 'selected' : '' }}>Under Review</option>
                            <option value="APPROVED" {{ $mechanic->status == 'APPROVED' ? 'selected' : '' }}>Approve</option>
                            <option value="REJECTED" {{ $mechanic->status == 'REJECTED' ? 'selected' : '' }}>Reject</option>
                            <option value="SUSPENDED" {{ $mechanic->status == 'SUSPENDED' ? 'selected' : '' }}>Suspend</option>
                        </select>
                    </div>
                    <div class="mb-3" id="rejection-reason-container" style="display: {{ $mechanic->status == 'REJECTED' ? 'block' : 'none' }};">
                        <label class="form-label">Reason for Rejection/Suspension</label>
                        <textarea name="rejection_reason" class="form-control" rows="3">{{ $mechanic->rejection_reason }}</textarea>
                    </div>
                    <button type="submit" class="btn btn-primary">Update Status</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    document.getElementById('status-select').addEventListener('change', function() {
        if(this.value === 'REJECTED' || this.value === 'SUSPENDED') {
            document.getElementById('rejection-reason-container').style.display = 'block';
        } else {
            document.getElementById('rejection-reason-container').style.display = 'none';
        }
    });
</script>
@endsection
