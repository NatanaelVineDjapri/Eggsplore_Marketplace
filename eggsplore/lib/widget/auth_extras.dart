import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';

/// Tiga keunggulan singkat untuk mengisi ruang kosong di halaman auth.
class AuthPerks extends StatelessWidget {
  /// Versi satu baris (ikon di samping teks) untuk layar yang sempit.
  final bool compact;
  const AuthPerks({super.key, this.compact = false});

  static const _items = [
    (Icons.payments_outlined, 'Bisa COD'),
    (Icons.account_balance_wallet_outlined, 'EggsplorePay'),
    (Icons.storefront_outlined, 'Banyak toko'),
  ];

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            for (final item in _items)
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$1, size: 18, color: AppColors.ink),
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.$2,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final item in _items)
            Expanded(
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.$1, size: 21, color: AppColors.ink),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Kotak info / tips kecil (ikon + teks).
class AuthNote extends StatelessWidget {
  final IconData icon;
  final String text;
  /// Tanpa kotak: hanya teks kecil di tengah (hemat ruang).
  final bool plain;
  const AuthNote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
    this.plain = false,
  });

  @override
  Widget build(BuildContext context) {
    if (plain) {
      return Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, height: 1.35, color: AppColors.muted),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris footer: "Sudah punya akun? Login".
class AuthFooterLink extends StatelessWidget {
  final String text;
  final String action;
  final VoidCallback onTap;
  const AuthFooterLink({
    super.key,
    required this.text,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: RichText(
            text: TextSpan(
              text: '$text ',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
              children: [
                TextSpan(
                  text: action,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary,
                    decorationThickness: 2.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
