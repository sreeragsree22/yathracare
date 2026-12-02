<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Brand;
use App\Models\VehicleType;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

class BrandController extends Controller
{
    public const CANONICAL_CATEGORIES = [
        'Cars & SUVs',
        'Motorcycles & Scooters',
        'Electric Vehicle Brands',
        'Trucks & Heavy Commercial Vehicles',
        'Buses & Coaches',
        'Vans & Light Commercial Vehicles',
        'Three-Wheelers & Auto Rickshaws',
        'Tractors & Agricultural Vehicles',
        'Construction & Off-Highway Equipment',
        'ATVs, UTVs & Off-Road Vehicles',
    ];

    private function getVehicleCategories(): array
    {
        $categories = self::CANONICAL_CATEGORIES;
        if (Schema::hasTable('vehicle_types')) {
            $dbCats = VehicleType::where('status', 1)->orderBy('id', 'asc')->pluck('name')->toArray();
            foreach ($dbCats as $c) {
                $clean = trim((string) $c);
                if ($clean !== '' && !in_array($clean, $categories, true)) {
                    $categories[] = $clean;
                }
            }
        }
        return $categories;
    }

    private function buildUniqueSlug(string $name, string $category, ?int $ignoreId = null): string
    {
        $base = Str::slug($name);
        $existsQuery = fn (string $candidate) => Brand::where('slug', $candidate)
            ->when($ignoreId !== null, fn ($q) => $q->where('id', '!=', $ignoreId))
            ->exists();

        if (!$existsQuery($base)) {
            return $base;
        }

        $withCategory = Str::slug($name . ' ' . $category);
        if (!$existsQuery($withCategory)) {
            return $withCategory;
        }

        $count = 2;
        while ($existsQuery($withCategory . '-' . $count)) {
            $count++;
        }
        return $withCategory . '-' . $count;
    }

    private function unlinkLogoIfUnused(?string $logoPath, int $excludeBrandId): void
    {
        if (!$logoPath || !file_exists(public_path($logoPath))) {
            return;
        }
        $stillUsed = Brand::where('logo', $logoPath)
            ->where('id', '!=', $excludeBrandId)
            ->exists();
        if (!$stillUsed) {
            @unlink(public_path($logoPath));
        }
    }

    public function brand(Request $request)
    {
        $query = Brand::query();
        $selectedCategory = trim((string) $request->query('vehicle_category', ''));

        if ($selectedCategory !== '') {
            $query->where('vehicle_category', $selectedCategory);
        }

        if ($request->has('search') && !empty(trim($request->search))) {
            $search = trim($request->search);
            $query->where(function($q) use ($search) {
                $q->where('name', 'LIKE', "%{$search}%")
                  ->orWhere('vehicle_category', 'LIKE', "%{$search}%")
                  ->orWhere('slug', 'LIKE', "%{$search}%")
                  ->orWhere('description', 'LIKE', "%{$search}%");
            });
        }

        $brands = $query->orderBy('id', 'desc')->paginate(20);
        $vehicleCategories = $this->getVehicleCategories();

        return view('superadmin.brand.brand', compact('brands', 'vehicleCategories', 'selectedCategory'));
    }

    public function brandStore(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:60',
            'vehicle_category' => 'required|string|max:100',
            'logo' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg,webp|max:2048',
            'description' => 'nullable|string|max:120',
            'status' => 'nullable|in:0,1',
        ]);

        $category = trim((string) $request->vehicle_category);
        $slug = $this->buildUniqueSlug($request->name, $category);

        $logoPath = null;
        if ($request->hasFile('logo')) {
            $image = $request->file('logo');
            $imageName = time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $destinationPath = public_path('uploads/brands');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $image->move($destinationPath, $imageName);
            $logoPath = 'uploads/brands/' . $imageName;
        }

        Brand::create([
            'name' => trim($request->name),
            'vehicle_category' => $category,
            'slug' => $slug,
            'logo' => $logoPath,
            'description' => $request->description,
            'status' => $request->has('status') ? $request->status : 1,
        ]);

        return redirect()->back()->with('success', 'Brand created successfully.');
    }

    public function brandEdit($id)
    {
        $brand = Brand::findOrFail($id);
        return response()->json($brand);
    }

    public function brandUpdate(Request $request, $id)
    {
        $brand = Brand::findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:60',
            'vehicle_category' => 'required|string|max:100',
            'logo' => 'nullable|image|mimes:jpeg,png,jpg,gif,svg,webp|max:2048',
            'description' => 'nullable|string|max:120',
            'status' => 'required|in:0,1',
        ]);

        $category = trim((string) $request->vehicle_category);
        $slug = $this->buildUniqueSlug($request->name, $category, (int) $id);

        $logoPath = $brand->logo;
        if ($request->hasFile('logo')) {
            $this->unlinkLogoIfUnused($brand->logo, (int) $id);

            $image = $request->file('logo');
            $imageName = time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $destinationPath = public_path('uploads/brands');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $image->move($destinationPath, $imageName);
            $logoPath = 'uploads/brands/' . $imageName;
        }

        $brand->update([
            'name' => trim($request->name),
            'vehicle_category' => $category,
            'slug' => $slug,
            'logo' => $logoPath,
            'description' => $request->description,
            'status' => $request->status,
        ]);

        return redirect()->back()->with('success', 'Brand updated successfully.');
    }

    public function brandDelete($id)
    {
        $brand = Brand::findOrFail($id);
        $this->unlinkLogoIfUnused($brand->logo, (int) $id);
        $brand->delete();

        return redirect()->back()->with('success', 'Brand deleted successfully.');
    }
}
