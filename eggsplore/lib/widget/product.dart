import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/provider/like_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/pages/detail_product_page.dart';
import 'package:eggsplore/widget/add_to_cart_button.dart';

/// Kartu produk bergaya marketplace (Shopee):
/// gambar dengan badge diskon & promo, nama 2 baris, harga berwarna
/// (+ harga coret), rating & jumlah terjual, info pengiriman, tombol keranjang.
///
/// Backend belum punya data diskon / jumlah terjual, jadi [discountPercent]
/// dan [soldCount] diisi dari [productId] secara deterministik (hanya tampilan)
/// kecuali pemanggil memberi nilai sendiri.
class ProductCard extends ConsumerWidget {
  final int productId;
  final String name;
  final double price;
  final String? image;
  final bool? isLiked;
  final double? rating;
  final int ratingCount;
  final String? shopName;
  final int? discountPercent;
  final int? soldCount;

  const ProductCard({
    super.key,
    required this.productId,
    required this.name,
    required this.price,
    this.image,
    this.isLiked,
    this.rating,
    this.ratingCount = 0,
    this.shopName,
    this.discountPercent,
    this.soldCount,
  });

  /// Diskon placeholder: sekitar 2 dari 3 produk punya diskon.
  static int? placeholderDiscount(int id) {
    if (id % 3 == 0) return null;
    const options = [10, 15, 20, 30, 40, 50];
    return options[id % options.length];
  }

  static int placeholderSold(int id) {
    const scales = [40, 150, 700, 2500, 9000];
    final scale = scales[id % scales.length];
    final h = (id * 9301 + 49297) % 233280;
    return scale + h % scale;
  }

  static String formatSold(int sold) {
    if (sold >= 1000) return '${sold ~/ 1000}RB+ terjual';
    return '$sold terjual';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatter = NumberFormat('#,###', 'id_ID');
    final likeState = ref.watch(likeStateProvider);
    final liked = isLiked ?? likeState[productId]?.userLiked ?? false;

    final discount = discountPercent ?? placeholderDiscount(productId);
    final sold = soldCount ?? placeholderSold(productId);
    final hasRating = (rating ?? 0) > 0;
    final originalPrice = discount == null
        ? null
        : price / (1 - discount / 100);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width * 0.45;

        // Tinggi terbatas (grid) -> gambar mengisi sisa; selain itu rasio tetap.
        Widget imageSlot(Widget child) => constraints.hasBoundedHeight
            ? Expanded(child: child)
            : AspectRatio(aspectRatio: 1.1, child: child);

        return SizedBox(
          width: cardWidth,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailProductPage(productId: productId),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gambar produk + badge (mengisi sisa tinggi kartu)
                  imageSlot(
                    Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: AppColors.canvas,
                          child: image != null && image!.isNotEmpty
                              ? Image.network(
                                  image!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                )
                              : const Center(
                                  child: Icon(
                                    Icons.image_outlined,
                                    color: AppColors.muted,
                                  ),
                                ),
                        ),
                        if (discount != null) ...[
                          // Badge diskon di pojok kanan atas
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.danger,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(10),
                                ),
                              ),
                              child: Text(
                                '$discount% off',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          // Label promo di kiri bawah gambar
                          Positioned(
                            left: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'PROMO',
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                        ],
                        // Tombol like kecil di kanan bawah
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: GestureDetector(
                            onTap: () => ref
                                .read(likeStateProvider.notifier)
                                .toggleLike(productId),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.32),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                liked ? Icons.favorite : Icons.favorite_border,
                                size: 15,
                                color: liked
                                    ? const Color(0xFFFF6B6B)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Info produk (tinggi menyesuaikan isi)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.25,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                'Rp${formatter.format(price)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.price,
                                ),
                              ),
                            ),
                            if (originalPrice != null) ...[
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Rp${formatter.format(originalPrice.round())}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.muted,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (hasRating) ...[
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 1),
                              Text(
                                rating!.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.ink,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  '|',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.border,
                                  ),
                                ),
                              ),
                            ],
                            Flexible(
                              child: Text(
                                formatSold(sold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.local_shipping_outlined,
                              size: 14,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            const Expanded(
                              child: Text(
                                '< 2 hari',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            AddToCartButton(
                              productId: productId,
                              productName: name,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
