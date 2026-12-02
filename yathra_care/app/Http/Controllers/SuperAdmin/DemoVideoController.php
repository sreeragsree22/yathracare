<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\DemoVideo;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Schema;
use Illuminate\Database\Schema\Blueprint;

class DemoVideoController extends Controller
{
    public function __construct()
    {
        $this->ensureDemoVideosTableExists();
    }

    private function ensureDemoVideosTableExists(): void
    {
        if (!Schema::hasTable('demo_videos')) {
            Schema::create('demo_videos', function (Blueprint $table) {
                $table->id();
                $table->string('title');
                $table->text('description')->nullable();
                $table->text('video_url')->nullable();
                $table->text('thumbnail_url')->nullable();
                $table->integer('duration_seconds')->default(60);
                $table->integer('display_order')->default(0);
                $table->boolean('is_active')->default(true);
                $table->timestamps();
            });

            // Seed initial demo videos
            DemoVideo::create([
                'title' => 'How to Book an Emergency Mechanic in 60 Seconds',
                'description' => 'Step-by-step walkthrough on requesting on-demand roadside assistance.',
                'video_url' => 'https://relaxplzz.com/yatracare/storage/videos/mechanic_guide.mp4',
                'thumbnail_url' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/mechanic_guide.jpg',
                'duration_seconds' => 95,
                'display_order' => 1,
                'is_active' => true,
            ]);

            DemoVideo::create([
                'title' => 'Managing Vehicle Documents Digitally',
                'description' => 'Learn how to store RC, Insurance, and PUC in your YathraCare garage vault.',
                'video_url' => 'https://relaxplzz.com/yatracare/storage/videos/docs_guide.mp4',
                'thumbnail_url' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/docs_guide.jpg',
                'duration_seconds' => 120,
                'display_order' => 2,
                'is_active' => true,
            ]);

            DemoVideo::create([
                'title' => 'Doorstep Car Detailing & Foam Wash',
                'description' => 'See our verified vehicle care partners deliver showroom finish at your home.',
                'video_url' => 'https://relaxplzz.com/yatracare/storage/videos/detailing_guide.mp4',
                'thumbnail_url' => 'https://relaxplzz.com/yatracare/storage/videos/thumbnails/detailing_guide.jpg',
                'duration_seconds' => 110,
                'display_order' => 3,
                'is_active' => true,
            ]);
        }
    }

    public function index(Request $request)
    {
        $query = DemoVideo::query();

        if ($request->filled('search')) {
            $search = trim($request->search);
            $query->where(function ($q) use ($search) {
                $q->where('title', 'LIKE', "%{$search}%")
                  ->orWhere('description', 'LIKE', "%{$search}%");
            });
        }

        $videos = $query->orderBy('display_order', 'asc')->orderBy('id', 'desc')->paginate(10);

        return view('superadmin.video.index', compact('videos'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:180',
            'description' => 'nullable|string|max:1000',
            'video_file' => 'nullable|mimes:mp4,mov,avi,webm|max:51200', // max 50MB
            'video_url' => 'nullable|string|max:500',
            'thumbnail_file' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:4096',
            'thumbnail_url' => 'nullable|string|max:500',
            'duration_seconds' => 'nullable|integer|min:1',
            'display_order' => 'nullable|integer',
            'is_active' => 'nullable|in:0,1',
        ]);

        $videoPath = $request->video_url;
        if ($request->hasFile('video_file')) {
            $file = $request->file('video_file');
            $fileName = 'video_' . time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destinationPath = public_path('uploads/videos');
            if (!file_exists($destinationPath)) {
                mkdir($destinationPath, 0777, true);
            }
            $file->move($destinationPath, $fileName);
            $videoPath = 'uploads/videos/' . $fileName;
        }

        $thumbPath = $request->thumbnail_url;
        if ($request->hasFile('thumbnail_file')) {
            $thumb = $request->file('thumbnail_file');
            $thumbName = 'thumb_' . time() . '_' . uniqid() . '.' . $thumb->getClientOriginalExtension();
            $destThumb = public_path('uploads/videos/thumbnails');
            if (!file_exists($destThumb)) {
                mkdir($destThumb, 0777, true);
            }
            $thumb->move($destThumb, $thumbName);
            $thumbPath = 'uploads/videos/thumbnails/' . $thumbName;
        }

        DemoVideo::create([
            'title' => $request->title,
            'description' => $request->description,
            'video_url' => $videoPath,
            'thumbnail_url' => $thumbPath,
            'duration_seconds' => $request->input('duration_seconds', 60),
            'display_order' => $request->input('display_order', 0),
            'is_active' => $request->has('is_active') ? (bool)$request->is_active : true,
        ]);

        return redirect()->back()->with('success', 'Demo video added successfully.');
    }

    public function edit($id)
    {
        $video = DemoVideo::findOrFail($id);
        return response()->json($video);
    }

    public function update(Request $request, $id)
    {
        $video = DemoVideo::findOrFail($id);

        $request->validate([
            'title' => 'required|string|max:180',
            'description' => 'nullable|string|max:1000',
            'video_file' => 'nullable|mimes:mp4,mov,avi,webm|max:51200',
            'video_url' => 'nullable|string|max:500',
            'thumbnail_file' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:4096',
            'thumbnail_url' => 'nullable|string|max:500',
            'duration_seconds' => 'nullable|integer|min:1',
            'display_order' => 'nullable|integer',
            'is_active' => 'required|in:0,1',
        ]);

        $videoPath = $video->video_url;
        if ($request->filled('video_url')) {
            $videoPath = $request->video_url;
        }
        if ($request->hasFile('video_file')) {
            if ($video->video_url && file_exists(public_path($video->video_url))) {
                @unlink(public_path($video->video_url));
            }
            $file = $request->file('video_file');
            $fileName = 'video_' . time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
            $destPath = public_path('uploads/videos');
            if (!file_exists($destPath)) {
                mkdir($destPath, 0777, true);
            }
            $file->move($destPath, $fileName);
            $videoPath = 'uploads/videos/' . $fileName;
        }

        $thumbPath = $video->thumbnail_url;
        if ($request->filled('thumbnail_url')) {
            $thumbPath = $request->thumbnail_url;
        }
        if ($request->hasFile('thumbnail_file')) {
            if ($video->thumbnail_url && file_exists(public_path($video->thumbnail_url))) {
                @unlink(public_path($video->thumbnail_url));
            }
            $thumb = $request->file('thumbnail_file');
            $thumbName = 'thumb_' . time() . '_' . uniqid() . '.' . $thumb->getClientOriginalExtension();
            $destThumb = public_path('uploads/videos/thumbnails');
            if (!file_exists($destThumb)) {
                mkdir($destThumb, 0777, true);
            }
            $thumb->move($destThumb, $thumbName);
            $thumbPath = 'uploads/videos/thumbnails/' . $thumbName;
        }

        $video->update([
            'title' => $request->title,
            'description' => $request->description,
            'video_url' => $videoPath,
            'thumbnail_url' => $thumbPath,
            'duration_seconds' => $request->input('duration_seconds', 60),
            'display_order' => $request->input('display_order', 0),
            'is_active' => (bool)$request->is_active,
        ]);

        return redirect()->back()->with('success', 'Demo video updated successfully.');
    }

    public function destroy($id)
    {
        $video = DemoVideo::findOrFail($id);

        if ($video->video_url && file_exists(public_path($video->video_url))) {
            @unlink(public_path($video->video_url));
        }

        if ($video->thumbnail_url && file_exists(public_path($video->thumbnail_url))) {
            @unlink(public_path($video->thumbnail_url));
        }

        $video->delete();

        return redirect()->back()->with('success', 'Demo video deleted successfully.');
    }
}
