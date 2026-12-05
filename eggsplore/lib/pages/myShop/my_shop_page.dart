import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/shop.dart';
import 'package:eggsplore/pages/myShop/modify_shop_info.dart';
import 'package:eggsplore/pages/provider/product_provider.dart';
import 'package:eggsplore/service/shop_service.dart';
import 'package:eggsplore/widget/my_product_card.dart';
import 'package:eggsplore/widget/shop_actions_card.dart';
import 'package:eggsplore/widget/shop_info_card.dart';
import 'package:eggsplore/widget/shop_stats_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Toko Saya: header, statistik asli dari backend, jalan pintas, dan produk.
class MyShopPage extends ConsumerStatefulWidget {
  const MyShopPage({super.key});

  @override
  ConsumerState<MyShopPage> createState() => _MyShopPageState();
}

class _MyShopPageState extends ConsumerState<MyShopPage> {
  Shop? _myShop;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyShopData();
  }

  Future<void> _fetchMyShopData() async {
    final shop = await ShopService.getMyShop();
    ref.invalidate(myProductsProvider);
    if (mounted) {
      setState(() {
        _myShop = shop;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: AppColors.canvas, body: _body());
  }

  Widget _body() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final shop = _myShop;
    if (shop == null) {
      return Column(
        children: [
          Container(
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
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: AppColors.ink,
                ),
                const Text(
                  'Toko Saya',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 54,
                      color: AppColors.muted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Kamu belum punya toko',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Fitur pembuatan toko belum tersedia di aplikasi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final productsAsync = ref.watch(myProductsProvider);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _fetchMyShopData,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          ShopInfoCard(
            shop: shop,
            onModify: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ModifyShopInfoPage()),
            ).then((_) => _fetchMyShopData()),
          ),
          ShopStatsStrip(shop: shop, productCount: shop.productsCount),
          const SizedBox(height: 8),
          const ShopActionsCard(),
          const SizedBox(height: 8),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Produk Saya',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.addProduct)
                          .then((_) => ref.invalidate(myProductsProvider)),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          productsAsync.when(
            data: (products) {
              if (products.isEmpty) {
                return Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 42,
                        color: AppColors.muted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Belum ada produk',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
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
                        childAspectRatio: 0.78,
                      ),
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return MyProductCard(
                      productId: p.id,
                      name: p.name,
                      price: p.price,
                      image: p.image,
                      stock: p.stock,
                    );
                  },
                ),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text('Gagal memuat produk: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
