<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Service;
use Illuminate\Support\Str;

class ServiceController extends Controller
{
    public function service(Request $request)
    {
        $query = Service::query();

        if ($request->has('search') && !empty(trim($request->search))) {
            $search = trim($request->search);
            $query->where(function($q) use ($search) {
                $q->where('name', 'LIKE', "%{$search}%")
                  ->orWhere('slug', 'LIKE', "%{$search}%")
                  ->orWhere('description', 'LIKE', "%{$search}%");
            });
        }

        $services = $query->orderBy('id', 'desc')->paginate(10);

        return view('superadmin.category.service', compact('services'));
    }

    public function serviceStore(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:60',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg,webp|max:2048',
            'description' => 'nullable|string|max:120',
            'status' => 'nullable|in:0,1',
        ]);

        $slug = Str::slug($request->name);
        $originalSlug = $slug;
        $count = 1;
        while (Service::where('slug', $slug)->exists()) {
            $slug = $originalSlug . '-' . $count;
            $count++;
        }

        $imagePath = null;
        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $imageName = time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destinationPath = public_path('uploads/services');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $file->move($destinationPath, $imageName);
            $imagePath = 'uploads/services/' . $imageName;
        }

        Service::create([
            'name' => $request->name,
            'slug' => $slug,
            'image' => $imagePath,
            'description' => $request->description,
            'status' => $request->has('status') ? $request->status : 1,
        ]);

        return redirect()->back()->with('success', 'Service created successfully.');
    }

    public function serviceEdit($id)
    {
        $service = Service::findOrFail($id);
        return response()->json($service);
    }

    public function serviceUpdate(Request $request, $id)
    {
        $service = Service::findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:60',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg,webp|max:2048',
            'description' => 'nullable|string|max:120',
            'status' => 'required|in:0,1',
        ]);

        $slug = Str::slug($request->name);
        $originalSlug = $slug;
        $count = 1;
        while (Service::where('slug', $slug)->where('id', '!=', $id)->exists()) {
            $slug = $originalSlug . '-' . $count;
            $count++;
        }

        $imagePath = $service->image;
        if ($request->hasFile('image')) {
            if ($service->image && file_exists(public_path($service->image))) {
                @unlink(public_path($service->image));
            }

            $file = $request->file('image');
            $imageName = time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destinationPath = public_path('uploads/services');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $file->move($destinationPath, $imageName);
            $imagePath = 'uploads/services/' . $imageName;
        }

        $service->update([
            'name' => $request->name,
            'slug' => $slug,
            'image' => $imagePath,
            'description' => $request->description,
            'status' => $request->status,
        ]);

        return redirect()->back()->with('success', 'Service updated successfully.');
    }

    public function serviceDelete($id)
    {
        $service = Service::findOrFail($id);
        
        if ($service->image && file_exists(public_path($service->image))) {
            @unlink(public_path($service->image));
        }

        $service->delete();

        return redirect()->back()->with('success', 'Service deleted successfully.');
    }
}
