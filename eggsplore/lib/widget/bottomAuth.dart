import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';

/// Tombol utama halaman auth. Isi amber bertinta gelap; kalau
/// [backgroundColor] putih, tampil sebagai tombol outline.
class BottomAuth extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;

  const BottomAuth({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor = AppColors.primary,
    this.textColor = AppColors.ink,
  });

  @override
  Widget build(BuildContext context) {
    final outlined = backgroundColor == Colors.white;
    final disabled = onPressed == null;

    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: outlined || disabled
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.45),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: disabled
              ? AppColors.primary.withValues(alpha: 0.55)
              : backgroundColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: outlined
                ? const BorderSide(color: AppColors.ink, width: 1.6)
                : BorderSide.none,
          ),
        ),
        child: Text(
          text.trim(),
          style: TextStyle(
            fontSize: 16.5,
            color: textColor,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
