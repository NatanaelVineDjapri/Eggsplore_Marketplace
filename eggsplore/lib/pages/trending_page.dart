import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/bar/bottom_nav.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/pages/provider/product_provider.dart';
import 'package:eggsplore/pages/search_page.dart';
import 'package:eggsplore/widget/TopNavBar.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Produk trending: header amber bermotif + grid produk dengan lencana peringkat.
class TrendingPage extends ConsumerWidget {
  const TrendingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(trendingProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          Container(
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
                    12,
                    MediaQuery.of(context).padding.top + 10,
                    12,
                    14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TopNavBar(
                        onChatTap: () =>
                            Navigator.pushNamed(context, AppRoutes.chat),
                        onSearch: (value) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SearchPage(query: value.trim()),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.ink,
                            size: 26,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Lagi Trending',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Produk yang paling banyak dicari saat ini',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.ink.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (err, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.failproductload,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(trendingProductsProvider),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return const Center(
                    child: Text(
                      AppStrings.Noitem,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async =>
                      ref.refresh(trendingProductsProvider.future),
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.64,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return Stack(
                        children: [
                          ProductCard(
                            productId: p.id,
                            name: p.name,
                            price: p.price,
                            image: p.imageUrl ?? p.image,
                            rating: p.averageRating,
                            ratingCount: p.ratingCount,
                          ),
                          if (index < 3)
                            Positioned(
                              top: 0,
                              left: 0,
                              child: _Rank(index + 1),
                            ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
    );
  }
}

class _Rank extends StatelessWidget {
  final int rank;
  const _Rank(this.rank);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Text(
        '#$rank',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
