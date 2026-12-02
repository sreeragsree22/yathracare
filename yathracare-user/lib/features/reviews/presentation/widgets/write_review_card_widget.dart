import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/reviews/data/models/user_reviews_model.dart';
import 'package:yathra_care/features/reviews/presentation/providers/reviews_providers.dart';

class WriteReviewCardWidget extends ConsumerStatefulWidget {
  final ToReviewItemModel booking;
  final VoidCallback onSubmitted;
  final VoidCallback onCancel;

  const WriteReviewCardWidget({
    super.key,
    required this.booking,
    required this.onSubmitted,
    required this.onCancel,
  });

  @override
  ConsumerState<WriteReviewCardWidget> createState() => _WriteReviewCardWidgetState();
}

class _WriteReviewCardWidgetState extends ConsumerState<WriteReviewCardWidget> {
  int _providerRating = 5;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_providerRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating from 1 to 5 stars'),
          backgroundColor: AppColors.sosRed,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final comment = _commentController.text.trim();
    final success = await ref.read(userReviewsProvider.notifier).submitReview(
          branchId: widget.booking.branchId,
          rating: _providerRating,
          reviewText: comment.isNotEmpty ? comment : null,
          categoryId: widget.booking.categorySlug,
        );

    if (mounted) {
      setState(() => _isSubmitting = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you! Your review has been submitted.'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onSubmitted();
      } else {
        final err = ref.read(userReviewsProvider).submitError ?? 'Failed to submit review';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: AppColors.sosRed,
          ),
        );
      }
    }
  }

  Widget _buildStarRating({
    required int currentRating,
    required Function(int) onRatingChanged,
  }) {
    return Row(
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final isSelected = starValue <= currentRating;
        return GestureDetector(
          onTap: () => onRatingChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Icon(
              isSelected ? Icons.star_rounded : Icons.star_border_rounded,
              color: isSelected ? Colors.amber : Colors.amber.shade300,
              size: 32.0,
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.primary.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Write a Review',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      '${widget.booking.serviceName} • ${widget.booking.branchName}',
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: Colors.black54,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20.0, color: Colors.black87),
                onPressed: widget.onCancel,
              ),
            ],
          ),
          const SizedBox(height: 14.0),

          // Rate Service Provider Section
          const Text(
            'Rate your experience with the service provider',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8.0),
          _buildStarRating(
            currentRating: _providerRating,
            onRatingChanged: (rating) => setState(() => _providerRating = rating),
          ),
          const SizedBox(height: 16.0),

          // Review text field
          const Text(
            'Write your review (Optional)',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6.0),
          TextField(
            controller: _commentController,
            maxLines: 3,
            style: const TextStyle(fontSize: 13.0, color: Colors.black),
            decoration: InputDecoration(
              hintText: 'Share details of your experience with this service centre...',
              hintStyle: const TextStyle(fontSize: 12.0, color: Colors.black38),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12.0),
            ),
          ),
          const SizedBox(height: 16.0),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: BorderSide(color: Colors.black.withAlpha(50)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                  onPressed: widget.onCancel,
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18.0,
                          height: 18.0,
                          child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
                        )
                      : const Text('Submit Review', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
