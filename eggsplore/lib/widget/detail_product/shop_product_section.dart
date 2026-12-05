import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/shop_products_args.dart';
import 'package:eggsplore/pages/provider/product_provider.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Lainnya di toko ini": produk lain dari toko yang sama.
class ShopProductsSection extends ConsumerWidget {
  final int shopId;
  final int currentProductId;

  const ShopProductsSection({
    super.key,
    required this.shopId,
    required this.currentProductId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shopProductsAsync = ref.watch(
      productsFromShopProvider(
        ShopProductsArgs(shopId: shopId, excludeProductId: currentProductId),
      ),
    );

    return shopProductsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (err, stack) => const SizedBox.shrink(),
      data: (products) {
        if (products.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(2, 0, 2, 10),
              child: Text(
                'Lainnya di toko ini',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              primary: false,
              padding: EdgeInsets.zero,
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.64,
              ),
              itemBuilder: (context, index) {
                final p = products[index];
                return ProductCard(
                  productId: p.id,
                  name: p.name,
                  price: p.price,
                  image: p.image,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
