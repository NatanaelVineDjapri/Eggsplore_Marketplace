import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/helper/image_helper.dart';
import 'package:flutter/material.dart';
import '../model/review.dart';

/// Satu ulasan pembeli: avatar, nama, bintang, komentar.
class ReviewTile extends StatelessWidget {
  final Review review;
  final bool showDivider;
  const ReviewTile({super.key, required this.review, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    final String imageUrl = ImageHelper.getImageUrl(review.userAvatar);
    final initial = review.userName.isNotEmpty
        ? review.userName[0].toUpperCase()
        : '?';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.border))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: Container(
                  width: 32,
                  height: 32,
                  color: AppColors.primary.withValues(alpha: 0.2),
                  alignment: Alignment.center,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Text(
                            initial,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        )
                      : Text(
                          initial,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (var i = 0; i < 5; i++)
                Icon(
                  i < review.rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: i < review.rating ? AppColors.primary : AppColors.border,
                  size: 16,
                ),
            ],
          ),
          if (review.comment != null && review.comment!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                review.comment!,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
