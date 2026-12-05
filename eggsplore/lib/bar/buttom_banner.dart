import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:flutter/material.dart';

/// Pita amber di dasar halaman welcome: kata-kata ditulis ink, dipisah titik,
/// dan memberi ruang untuk gesture bar sistem.
class BottomBanner extends StatelessWidget {
  const BottomBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final words = AppStrings.bottomBannerText
        .map((t) => t.replaceAll('.', '').trim())
        .toList();
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(
        12,
        14,
        12,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < words.length; i++) ...[
            if (i > 0)
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              words[i],
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
