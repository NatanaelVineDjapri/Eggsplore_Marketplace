import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/model/shop.dart';
import 'package:eggsplore/pages/chat_account_page.dart';
import 'package:eggsplore/pages/chat_page.dart';
import 'package:eggsplore/pages/provider/shop_provider.dart';
import 'package:eggsplore/widget/detail_product/follow_button.dart';
import 'package:eggsplore/widget/expandable_description.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:eggsplore/widget/shop_stats_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Halaman toko: header amber bermotif, statistik asli dari backend,
/// tombol Chat / Ikuti, deskripsi, dan grid produk toko.
class ShopProfilePage extends ConsumerWidget {
  final int shopId;
  const ShopProfilePage({super.key, required this.shopId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopState = ref.watch(shopProvider(shopId));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: shopState.when(
        loading: () => Column(
          children: [
            _TopBar(title: 'Toko'),
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          ],
        ),
        error: (error, stack) => Column(
          children: [
            _TopBar(title: 'Toko'),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 44,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Gagal memuat toko',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(shopProvider(shopId)),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        data: (data) {
          final shop = data.shop;
          final products = data.products;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              _Header(shop: shop),
              ShopStatsStrip(shop: shop, productCount: products.length),
              if (shop.description.trim().isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  color: AppColors.surface,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tentang Toko',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ExpandableDescription(text: shop.description),
                    ],
                  ),
                ),
              Container(
                margin: const EdgeInsets.only(top: 8),
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Semua Produk',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      '${products.length} produk',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (products.isEmpty)
                Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 40,
                        color: AppColors.muted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Toko ini belum punya produk',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.64,
                        ),
                    itemBuilder: (context, i) {
                      final p = products[i];
                      return ProductCard(
                        productId: p.id,
                        name: p.name,
                        price: p.price,
                        image: p.image,
                        rating: p.averageRating,
                        ratingCount: p.ratingCount,
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Bar atas sederhana untuk state loading / error.
class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(
        4,
        MediaQuery.of(context).padding.top + 4,
        8,
        8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Shop shop;
  const _Header({required this.shop});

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
              14,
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
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ChatPage()),
                      ),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Container(
                            width: 62,
                            height: 62,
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
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatDetailPage(
                                  userId: shop.userId,
                                  username: shop.name,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 17,
                            ),
                            label: const Text('Chat'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.ink,
                              backgroundColor: Colors.white,
                              side: BorderSide.none,
                              textStyle: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: FollowButton(expanded: true, onAmber: true),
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
