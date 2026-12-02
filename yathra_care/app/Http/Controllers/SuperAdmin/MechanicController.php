<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\Mechanic;
use Illuminate\Http\Request;

class MechanicController extends Controller
{
    public function index()
    {
        $mechanics = Mechanic::with('user')->orderBy('created_at', 'desc')->get();
        return view('superadmin.mechanic.index', compact('mechanics'));
    }

    public function show($id)
    {
        $mechanic = Mechanic::with('user')->findOrFail($id);
        return view('superadmin.mechanic.show', compact('mechanic'));
    }

    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:APPROVED,REJECTED,UNDER_REVIEW,SUSPENDED',
            'rejection_reason' => 'nullable|string'
        ]);

        $mechanic = Mechanic::findOrFail($id);
        $mechanic->status = $request->status;
        $mechanic->rejection_reason = $request->status === 'REJECTED' ? $request->rejection_reason : null;
        $mechanic->save();

        return back()->with('success', 'Mechanic status updated successfully.');
    }
}
