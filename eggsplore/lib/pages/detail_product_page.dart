import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/helper/image_helper.dart';
import 'package:eggsplore/model/product.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';
import 'package:eggsplore/pages/provider/like_provider.dart';
import 'package:eggsplore/pages/review_page.dart';
import 'package:eggsplore/widget/detail_product/add_to_cart_button2.dart';
import 'package:eggsplore/widget/detail_product/buy_now_button.dart';
import 'package:eggsplore/widget/detail_product/chat_button_product.dart';
import 'package:eggsplore/widget/detail_product/follow_button.dart';
import 'package:eggsplore/widget/detail_product/shop_product_section.dart';
import 'package:eggsplore/widget/expandable_description.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:eggsplore/widget/recommendation_section.dart';
import 'package:eggsplore/widget/review_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'provider/product_provider.dart';
import 'shop_profile_page.dart';

class DetailProductPage extends ConsumerWidget {
  final int productId;
  const DetailProductPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(productId));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: productAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (err, stack) => SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: BackButton(onPressed: () => Navigator.pop(context)),
              ),
              Expanded(
                child: Center(child: Text('${AppStrings.failproductload} $err')),
              ),
            ],
          ),
        ),
        data: (product) => _Body(product: product),
      ),
      bottomNavigationBar: productAsync.maybeWhen(
        data: (product) => _BottomBar(product: product),
        orElse: () => null,
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  final Product product;
  const _Body({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final discount = ProductCard.placeholderDiscount(product.id);
    final sold = ProductCard.placeholderSold(product.id);
    final original = discount == null
        ? null
        : product.price / (1 - discount / 100);
    final liked = ref.watch(likeStateProvider)[product.id]?.userLiked ?? false;
    final reviews = ref.watch(reviewsProvider(product.id));
    final reviewCount = reviews.valueOrNull?.length ?? 0;
    final cartCount = ref.watch(cartProvider).length;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: width,
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 1,
          leadingWidth: 56,
          leading: _RoundIcon(
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.pop(context),
          ),
          actions: [
            _RoundIcon(
              icon: Icons.chat_bubble_outline_rounded,
              onTap: () => Navigator.pushNamed(context, AppRoutes.chat),
            ),
            _RoundIcon(
              icon: Icons.shopping_cart_outlined,
              badge: cartCount,
              onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
            ),
            const SizedBox(width: 16),
          ],
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.pin,
            background: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: AppColors.canvas),
                Image.network(
                  product.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 48,
                      color: AppColors.muted,
                    ),
                  ),
                ),
                if (discount != null)
                  Positioned(
                    left: 0,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Diskon $discount%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Harga, nama, rating
        SliverToBoxAdapter(
          child: Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.price,
                      ),
                    ),
                    if (original != null) ...[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          formatRupiah(original.roundToDouble()),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton(
                      onPressed: () => ref
                          .read(likeStateProvider.notifier)
                          .toggleLike(product.id),
                      icon: Icon(
                        liked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: liked ? const Color(0xFFFF5A5F) : AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      product.averageRating > 0
                          ? product.averageRating.toStringAsFixed(1)
                          : 'Baru',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (reviewCount > 0)
                      Text(
                        ' ($reviewCount ulasan)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    const _Dot(),
                    Text(
                      ProductCard.formatSold(sold),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(
                      Icons.inventory_2_outlined,
                      product.stock > 0
                          ? 'Stok ${product.stock}'
                          : 'Stok habis',
                      product.stock > 0 ? AppColors.ink : AppColors.danger,
                    ),
                    const _Chip(
                      Icons.payments_outlined,
                      'Bisa COD',
                      AppColors.success,
                    ),
                    const _Chip(
                      Icons.local_shipping_outlined,
                      'Tiba < 2 hari',
                      AppColors.success,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // Toko
        SliverToBoxAdapter(child: _ShopCard(product: product)),

        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // Deskripsi
        SliverToBoxAdapter(
          child: _Section(
            title: AppStrings.proddesc,
            child: ExpandableDescription(text: product.description),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // Ulasan
        SliverToBoxAdapter(
          child: _ReviewsSection(product: product, ref: ref),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
          sliver: SliverToBoxAdapter(
            child: ShopProductsSection(
              shopId: product.shopId,
              currentProductId: product.id,
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(10, 8, 10, 24),
          sliver: SliverToBoxAdapter(child: RecommendationSection()),
        ),
      ],
    );
  }
}

class _ShopCard extends StatelessWidget {
  final Product product;
  const _ShopCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final String shopImageUrl = ImageHelper.getImageUrl(product.shopImage ?? '');
    final name = product.shopName.isNotEmpty ? product.shopName : product.userName;

    void openShop() => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShopProfilePage(shopId: product.shopId),
      ),
    );

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          GestureDetector(
            onTap: openShop,
            child: ClipOval(
              child: Container(
                width: 50,
                height: 50,
                color: AppColors.primary.withValues(alpha: 0.2),
                child: shopImageUrl.isNotEmpty
                    ? Image.network(
                        shopImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.storefront_rounded,
                          color: AppColors.ink,
                        ),
                      )
                    : const Icon(Icons.storefront_rounded, color: AppColors.ink),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: openShop,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Row(
                    children: [
                      Text(
                        'Kunjungi toko',
                        style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          FollowButton(
            isInitiallyFollowing: false,
            onFollow: () => debugPrint('Followed toko'),
            onUnfollow: () => debugPrint('Unfollowed toko'),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  final Product product;
  final WidgetRef ref;
  const _ReviewsSection({required this.product, required this.ref});

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(reviewsProvider(product.id));

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      width: double.infinity,
      child: reviewsAsync.when(
        loading: () => const SizedBox(
          height: 60,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
        error: (_, _) => const SizedBox.shrink(),
        data: (reviews) {
          void seeAll() => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AllReviewsPage(productId: product.id),
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: reviews.isEmpty ? null : seeAll,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ulasan Pembeli${reviews.isEmpty ? '' : ' (${reviews.length})'}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (reviews.isNotEmpty) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      Text(
                        ' ${product.averageRating.toStringAsFixed(1)}/5',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.muted,
                      ),
                    ],
                  ],
                ),
              ),
              if (reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Center(
                    child: Text(
                      AppStrings.dmnoreview,
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ),
                )
              else ...[
                const SizedBox(height: 4),
                for (var i = 0; i < reviews.length && i < 3; i++)
                  ReviewTile(
                    review: reviews[i],
                    showDivider: i < reviews.length - 1 && i < 2,
                  ),
                if (reviews.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: seeAll,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(AppStrings.seeallrev),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final Product product;
  const _BottomBar({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              ChatButtonProduct(product: product, primaryColor: AppColors.primary),
              const SizedBox(width: 10),
              AddToCartButtonProduct(product: product, color: AppColors.primary),
              const SizedBox(width: 10),
              BuyNowButton(color: AppColors.primary, product: product),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Chip(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8),
    child: Text('|', style: TextStyle(color: AppColors.border)),
  );
}

/// Tombol bulat semi-transparan di atas gambar produk.
class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badge;
  const _RoundIcon({required this.icon, required this.onTap, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              elevation: 1.5,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(icon, size: 20, color: AppColors.ink),
                ),
              ),
            ),
            if (badge > 0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
