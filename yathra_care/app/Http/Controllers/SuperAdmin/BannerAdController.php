<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\BannerAd;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Schema;
use Illuminate\Database\Schema\Blueprint;

class BannerAdController extends Controller
{
    public function __construct()
    {
        $this->ensureBannerAdsTableExists();
    }

    private function ensureBannerAdsTableExists(): void
    {
        if (!Schema::hasTable('banner_ads')) {
            Schema::create('banner_ads', function (Blueprint $table) {
                $table->id();
                $table->string('title');
                $table->string('subtitle')->nullable();
                $table->text('image_url')->nullable();
                $table->string('action_type')->default('category'); // category, url, none
                $table->string('target_category')->nullable();
                $table->text('target_url')->nullable();
                $table->integer('display_order')->default(0);
                $table->boolean('is_active')->default(true);
                $table->timestamps();
            });

            // Seed default banner ads
            BannerAd::create([
                'title' => 'Monsoon Care Package',
                'subtitle' => 'Get free 40-point vehicle inspection at certified workshops',
                'image_url' => 'assets/images/workshop.png',
                'action_type' => 'category',
                'target_category' => 'workshop',
                'display_order' => 1,
                'is_active' => true,
            ]);

            BannerAd::create([
                'title' => '24x7 Roadside Assistance',
                'subtitle' => 'Immediate towing and on-demand mechanics at flat rates',
                'image_url' => 'assets/images/towing.png',
                'action_type' => 'category',
                'target_category' => 'towing',
                'display_order' => 2,
                'is_active' => true,
            ]);

            BannerAd::create([
                'title' => 'Fast EV Charging Hubs',
                'subtitle' => 'Locate high-speed DC fast chargers across Kerala',
                'image_url' => 'assets/images/charging-station.png',
                'action_type' => 'category',
                'target_category' => 'ev_charging',
                'display_order' => 3,
                'is_active' => true,
            ]);
        }
    }

    public function index(Request $request)
    {
        $query = BannerAd::query();

        if ($request->filled('search')) {
            $search = trim($request->search);
            $query->where(function ($q) use ($search) {
                $q->where('title', 'LIKE', "%{$search}%")
                  ->orWhere('subtitle', 'LIKE', "%{$search}%")
                  ->orWhere('target_category', 'LIKE', "%{$search}%");
            });
        }

        $banners = $query->orderBy('display_order', 'asc')->orderBy('id', 'desc')->paginate(10);

        return view('superadmin.banner.index', compact('banners'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:150',
            'subtitle' => 'nullable|string|max:255',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,webp,svg|max:4096',
            'image_url' => 'nullable|string|max:500',
            'action_type' => 'required|in:category,url,none',
            'target_category' => 'nullable|string|max:80',
            'target_url' => 'nullable|string|max:500',
            'display_order' => 'nullable|integer',
            'is_active' => 'nullable|in:0,1',
        ]);

        $imagePath = $request->image_url;

        if ($request->hasFile('image')) {
            $image = $request->file('image');
            $imageName = 'banner_' . time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $destinationPath = public_path('uploads/banners');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $image->move($destinationPath, $imageName);
            $imagePath = 'uploads/banners/' . $imageName;
        }

        BannerAd::create([
            'title' => $request->title,
            'subtitle' => $request->subtitle,
            'image_url' => $imagePath,
            'action_type' => $request->action_type,
            'target_category' => $request->target_category,
            'target_url' => $request->target_url,
            'display_order' => $request->input('display_order', 0),
            'is_active' => $request->has('is_active') ? (bool)$request->is_active : true,
        ]);

        return redirect()->back()->with('success', 'Banner ad created successfully.');
    }

    public function edit($id)
    {
        $banner = BannerAd::findOrFail($id);
        return response()->json($banner);
    }

    public function update(Request $request, $id)
    {
        $banner = BannerAd::findOrFail($id);

        $request->validate([
            'title' => 'required|string|max:150',
            'subtitle' => 'nullable|string|max:255',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,webp,svg|max:4096',
            'image_url' => 'nullable|string|max:500',
            'action_type' => 'required|in:category,url,none',
            'target_category' => 'nullable|string|max:80',
            'target_url' => 'nullable|string|max:500',
            'display_order' => 'nullable|integer',
            'is_active' => 'required|in:0,1',
        ]);

        $imagePath = $banner->image_url;
        if ($request->filled('image_url')) {
            $imagePath = $request->image_url;
        }

        if ($request->hasFile('image')) {
            // Delete old file if exists in uploads
            if ($banner->image_url && file_exists(public_path($banner->image_url))) {
                @unlink(public_path($banner->image_url));
            }

            $image = $request->file('image');
            $imageName = 'banner_' . time() . '_' . uniqid() . '.' . $image->getClientOriginalExtension();
            $destinationPath = public_path('uploads/banners');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $image->move($destinationPath, $imageName);
            $imagePath = 'uploads/banners/' . $imageName;
        }

        $banner->update([
            'title' => $request->title,
            'subtitle' => $request->subtitle,
            'image_url' => $imagePath,
            'action_type' => $request->action_type,
            'target_category' => $request->target_category,
            'target_url' => $request->target_url,
            'display_order' => $request->input('display_order', 0),
            'is_active' => (bool)$request->is_active,
        ]);

        return redirect()->back()->with('success', 'Banner ad updated successfully.');
    }

    public function destroy($id)
    {
        $banner = BannerAd::findOrFail($id);

        if ($banner->image_url && file_exists(public_path($banner->image_url))) {
            @unlink(public_path($banner->image_url));
        }

        $banner->delete();

        return redirect()->back()->with('success', 'Banner ad deleted successfully.');
    }
}
