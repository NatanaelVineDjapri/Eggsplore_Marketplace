import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'formatter.dart';

/// Chip nominal top up. Dipilih dulu, baru dikonfirmasi lewat tombol bawah.
class TopUpItem extends StatelessWidget {
  final double amount;
  final bool selected;
  final ValueChanged<double> onTap;

  const TopUpItem({
    super.key,
    required this.amount,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(amount),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.14)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                formatRupiah(amount),
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              const Positioned(
                top: 6,
                right: 6,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
