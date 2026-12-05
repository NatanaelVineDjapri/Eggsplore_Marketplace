import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/random_product_grid.dart';
import 'package:flutter/material.dart';

/// Judul tengah dengan garis di kiri-kanan + grid produk rekomendasi.
class RecommendationSection extends StatelessWidget {
  final String title;
  const RecommendationSection({super.key, this.title = 'You May Also Like'});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
        ),
        const RandomProductsGrid(showTitle: false),
      ],
    );
  }
}
