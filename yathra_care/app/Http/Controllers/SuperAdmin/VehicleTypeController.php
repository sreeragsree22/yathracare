<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\VehicleType;
use Illuminate\Support\Str;

class VehicleTypeController extends Controller
{
    public function vehicleType(Request $request)
    {
        $query = VehicleType::query();

        if ($request->has('search') && !empty(trim($request->search))) {
            $search = trim($request->search);
            $query->where(function($q) use ($search) {
                $q->where('name', 'LIKE', "%{$search}%")
                  ->orWhere('slug', 'LIKE', "%{$search}%")
                  ->orWhere('description', 'LIKE', "%{$search}%");
            });
        }

        $vehicleTypes = $query->orderBy('id', 'desc')->paginate(10);

        return view('superadmin.category.vehicle_type', compact('vehicleTypes'));
    }

    public function vehicleTypeStore(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:100',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg,webp|max:2048',
            'description' => 'nullable|string|max:120',
            'status' => 'nullable|in:0,1',
        ]);

        $slug = Str::slug($request->name);
        $originalSlug = $slug;
        $count = 1;
        while (VehicleType::where('slug', $slug)->exists()) {
            $slug = $originalSlug . '-' . $count;
            $count++;
        }

        $imagePath = null;
        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $imageName = time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destinationPath = public_path('uploads/vehicle_types');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $file->move($destinationPath, $imageName);
            $imagePath = 'uploads/vehicle_types/' . $imageName;
        }

        VehicleType::create([
            'name' => $request->name,
            'slug' => $slug,
            'image' => $imagePath,
            'description' => $request->description,
            'status' => $request->has('status') ? $request->status : 1,
        ]);

        return redirect()->back()->with('success', 'Vehicle Type created successfully.');
    }

    public function vehicleTypeEdit($id)
    {
        $vehicleType = VehicleType::findOrFail($id);
        return response()->json($vehicleType);
    }

    public function vehicleTypeUpdate(Request $request, $id)
    {
        $vehicleType = VehicleType::findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:100',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg,webp|max:2048',
            'description' => 'nullable|string|max:120',
            'status' => 'required|in:0,1',
        ]);

        $slug = Str::slug($request->name);
        $originalSlug = $slug;
        $count = 1;
        while (VehicleType::where('slug', $slug)->where('id', '!=', $id)->exists()) {
            $slug = $originalSlug . '-' . $count;
            $count++;
        }

        $imagePath = $vehicleType->image;
        if ($request->hasFile('image')) {
            if ($vehicleType->image && file_exists(public_path($vehicleType->image))) {
                @unlink(public_path($vehicleType->image));
            }

            $file = $request->file('image');
            $imageName = time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destinationPath = public_path('uploads/vehicle_types');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $file->move($destinationPath, $imageName);
            $imagePath = 'uploads/vehicle_types/' . $imageName;
        }

        $vehicleType->update([
            'name' => $request->name,
            'slug' => $slug,
            'image' => $imagePath,
            'description' => $request->description,
            'status' => $request->status,
        ]);

        return redirect()->back()->with('success', 'Vehicle Type updated successfully.');
    }

    public function vehicleTypeDelete($id)
    {
        $vehicleType = VehicleType::findOrFail($id);
        
        if ($vehicleType->image && file_exists(public_path($vehicleType->image))) {
            @unlink(public_path($vehicleType->image));
        }

        $vehicleType->delete();

        return redirect()->back()->with('success', 'Vehicle Type deleted successfully.');
    }
}
