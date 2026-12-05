import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/shop.dart';
import 'package:eggsplore/pages/shop_profile_page.dart';
import 'package:flutter/material.dart';

/// Baris hasil pencarian toko: avatar, nama, alamat, deskripsi singkat.
class ShopCard extends StatelessWidget {
  final Shop shop;

  const ShopCard({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    final hasImage = shop.image.isNotEmpty;
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ShopProfilePage(shopId: shop.id)),
      ),
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipOval(
              child: Container(
                width: 52,
                height: 52,
                color: AppColors.primary.withValues(alpha: 0.2),
                child: hasImage
                    ? Image.network(
                        shop.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _Fallback(),
                      )
                    : const _Fallback(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  if (shop.address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            shop.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (shop.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      shop.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback();
  @override
  Widget build(BuildContext context) =>
      const Icon(Icons.storefront_rounded, color: AppColors.ink);
}
