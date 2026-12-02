<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Provider;
use App\Models\ProviderRating;
use Illuminate\Http\Request;

class CustomerReviewController extends Controller
{
    /**
     * Submit a rating/review for a provider.
     * Rating scale: 1 to 10.
     */
    public function store(Request $request, $providerId)
    {
        $request->validate([
            'rating' => 'required|integer|min:1|max:10',
            'review_text' => 'nullable|string|max:1000',
            'customer_name' => 'nullable|string|max:255',
            'booking_reference' => 'nullable|string|max:100',
        ]);

        $provider = Provider::findOrFail($providerId);
        $user = $request->user();

        // Prevent duplicate review for the same booking reference if provided
        if ($request->filled('booking_reference')) {
            $existing = ProviderRating::where('provider_id', $provider->id)
                ->where('booking_reference', $request->booking_reference)
                ->first();

            if ($existing) {
                return response()->json([
                    'success' => false,
                    'message' => 'A review has already been submitted for this booking/service reference.'
                ], 422);
            }
        }

        $customerName = $request->customer_name;
        if ($user && empty($customerName)) {
            $customerName = $user->name;
        }

        $rating = ProviderRating::create([
            'provider_id' => $provider->id,
            'customer_id' => $user ? $user->id : null,
            'customer_name' => $customerName ?? 'Verified Customer',
            'booking_reference' => $request->booking_reference,
            'rating' => (int) $request->rating,
            'review_text' => $request->review_text,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Thank you for submitting your review.',
            'data' => [
                'id' => $rating->id,
                'provider_id' => $rating->provider_id,
                'rating' => $rating->rating,
                'review_text' => $rating->review_text,
                'customer_name' => $rating->customer_name,
                'booking_reference' => $rating->booking_reference,
                'created_at' => $rating->created_at->toIso8601String(),
                'provider_average_rating' => $provider->fresh()->average_rating,
                'provider_total_reviews' => $provider->fresh()->total_reviews,
            ]
        ], 201);
    }

    /**
     * List reviews and average rating for a provider.
     */
    public function index($providerId)
    {
        $provider = Provider::findOrFail($providerId);

        $reviews = ProviderRating::where('provider_id', $provider->id)
            ->orderBy('created_at', 'desc')
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data' => [
                'provider_id' => $provider->id,
                'business_name' => $provider->business_name,
                'average_rating' => $provider->average_rating,
                'total_reviews' => $provider->total_reviews,
                'reviews' => $reviews->items(),
                'pagination' => [
                    'current_page' => $reviews->currentPage(),
                    'last_page' => $reviews->lastPage(),
                    'per_page' => $reviews->perPage(),
                    'total' => $reviews->total(),
                ]
            ]
        ]);
    }
}
