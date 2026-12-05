import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Pesanan Saya": pintasan ke daftar pesanan dengan jumlah dari backend.
class ProfileActionsCard extends ConsumerWidget {
  const ProfileActionsCard({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, String route) async {
    await Navigator.pushNamed(context, route);
    ref.invalidate(orderSummaryProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(orderSummaryProvider).valueOrNull;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _open(context, ref, AppRoutes.transaction),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                children: const [
                  Expanded(
                    child: Text(
                      'Pesanan Saya',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    'Lihat Riwayat Pesanan',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Dikemas',
                  count: summary?.process ?? 0,
                  onTap: () => _open(context, ref, AppRoutes.onProcess),
                ),
              ),
              Expanded(
                child: _ActionItem(
                  icon: Icons.local_shipping_outlined,
                  label: 'Dikirim',
                  count: summary?.sent ?? 0,
                  onTap: () => _open(context, ref, AppRoutes.sent),
                ),
              ),
              Expanded(
                child: _ActionItem(
                  icon: Icons.rate_review_outlined,
                  label: 'Beri Penilaian',
                  count: summary?.toReview ?? 0,
                  onTap: () => _open(context, ref, AppRoutes.reviews),
                ),
              ),
              Expanded(
                child: _ActionItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Riwayat',
                  count: 0,
                  onTap: () => _open(context, ref, AppRoutes.transaction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, size: 24, color: AppColors.ink),
                ),
                if (count > 0)
                  Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
