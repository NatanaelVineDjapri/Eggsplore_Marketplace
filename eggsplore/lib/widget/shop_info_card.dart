import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/model/shop.dart';
import 'package:flutter/material.dart';

/// Header Toko Saya: amber bermotif buah, avatar, nama, deskripsi,
/// dan tombol edit info toko.
class ShopInfoCard extends StatelessWidget {
  final Shop shop;
  final VoidCallback onModify;

  const ShopInfoCard({super.key, required this.shop, required this.onModify});

  @override
  Widget build(BuildContext context) {
    final hasImage = shop.image.isNotEmpty;
    return Container(
      color: AppColors.primary,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.shopPattern,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              4,
              MediaQuery.of(context).padding.top + 4,
              12,
              18,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.ink,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Toko Saya',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onModify,
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 34),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Container(
                            width: 64,
                            height: 64,
                            color: AppColors.canvas,
                            child: hasImage
                                ? Image.network(
                                    shop.image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const _ShopIcon(),
                                  )
                                : const _ShopIcon(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shop.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: AppColors.ink.withValues(alpha: 0.75),
                                ),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    shop.address.isEmpty
                                        ? 'Alamat belum diisi'
                                        : shop.address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.ink.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (shop.description.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                shop.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.3,
                                  color: AppColors.ink.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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

class _ShopIcon extends StatelessWidget {
  const _ShopIcon();
  @override
  Widget build(BuildContext context) =>
      const Icon(Icons.storefront_rounded, size: 30, color: AppColors.muted);
}
