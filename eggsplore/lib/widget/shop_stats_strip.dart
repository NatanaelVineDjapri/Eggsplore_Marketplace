import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/shop.dart';
import 'package:flutter/material.dart';

/// Strip statistik: rating, terjual, produk, bergabung — semua dari backend.
class ShopStatsStrip extends StatelessWidget {
  final Shop shop;
  final int productCount;
  const ShopStatsStrip({super.key, required this.shop, required this.productCount});

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  Widget build(BuildContext context) {
    final rating = shop.ratingCount > 0
        ? shop.averageRating.toStringAsFixed(1)
        : '-';
    final products = shop.productsCount > 0 ? shop.productsCount : productCount;
    final j = shop.createdAt.toLocal();
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _Stat(
              icon: Icons.star_rounded,
              iconColor: AppColors.primary,
              value: rating,
              label: shop.ratingCount > 0
                  ? '${shop.ratingCount} ulasan'
                  : 'Belum ada ulasan',
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            _Stat(
              icon: Icons.shopping_bag_outlined,
              iconColor: AppColors.ink,
              value: '${shop.soldCount}',
              label: 'Produk terjual',
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            _Stat(
              icon: Icons.inventory_2_outlined,
              iconColor: AppColors.ink,
              value: '$products',
              label: 'Produk',
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            _Stat(
              icon: Icons.calendar_today_outlined,
              iconColor: AppColors.ink,
              value: '${_months[j.month - 1]} ${j.year}',
              label: 'Bergabung',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  const _Stat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
