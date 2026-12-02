@extends('superadmin.layout')

@section('content')
<div class="page-header">
    <div class="add-item d-flex">
        <div class="page-title">
            <h4>Mechanics List</h4>
            <h6>Manage all registered independent mechanics</h6>
        </div>
    </div>
</div>

<div class="card table-list-card">
    <div class="card-body">
        <div class="table-top">
            <div class="search-set">
                <div class="search-input">
                    <a href="" class="btn btn-searchset"><i data-feather="search" class="feather-search"></i></a>
                </div>
            </div>
        </div>
        
        <div class="table-responsive">
            <table class="table  datanew">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Full Name</th>
                        <th>Mobile</th>
                        <th>Email</th>
                        <th>ID Number</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach($mechanics as $mechanic)
                    <tr>
                        <td>{{ $loop->iteration }}</td>
                        <td>{{ $mechanic->full_name }}</td>
                        <td>{{ $mechanic->mobile_number }}</td>
                        <td>{{ $mechanic->email_address ?? 'N/A' }}</td>
                        <td>{{ $mechanic->id_number ?? 'N/A' }}</td>
                        <td>
                            @if($mechanic->status == 'APPROVED')
                                <span class="badges bg-lightgreen">{{ $mechanic->status }}</span>
                            @elseif($mechanic->status == 'REJECTED')
                                <span class="badges bg-lightred">{{ $mechanic->status }}</span>
                            @elseif($mechanic->status == 'UNDER_REVIEW')
                                <span class="badges bg-lightyellow">{{ $mechanic->status }}</span>
                            @else
                                <span class="badges bg-lightgrey">{{ $mechanic->status }}</span>
                            @endif
                        </td>
                        <td class="action-table-data">
                            <div class="edit-delete-action">
                                <a class="me-2 p-2" href="{{ route('mechanic.show', $mechanic->id) }}">
                                    <i data-feather="eye" class="feather-eye"></i>
                                </a>
                            </div>
                        </td>
                    </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
