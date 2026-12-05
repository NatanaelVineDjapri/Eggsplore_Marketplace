import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';

/// Tiga jalan pintas pengelolaan toko dengan kotak ikon pastel.
class ShopActionsCard extends StatelessWidget {
  const ShopActionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          _Action(
            icon: Icons.receipt_long_outlined,
            label: 'Pesanan Toko',
            color: const Color(0xFFFFF1D0),
            onTap: () => Navigator.pushNamed(context, AppRoutes.shopOrders),
          ),
          _Action(
            icon: Icons.task_alt_rounded,
            label: 'Pesanan Selesai',
            color: const Color(0xFFDDF3E4),
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.completedOrders),
          ),
          _Action(
            icon: Icons.add_box_outlined,
            label: 'Tambah Produk',
            color: const Color(0xFFE0EBFF),
            onTap: () => Navigator.pushNamed(context, AppRoutes.addProduct),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Action({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 25, color: AppColors.ink),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
