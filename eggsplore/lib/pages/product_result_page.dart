import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/provider/product_provider.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Produk hasil pencarian dengan pilihan urutan.
class ProductResultPage extends ConsumerStatefulWidget {
  final String query;

  const ProductResultPage({super.key, required this.query});

  @override
  ConsumerState<ProductResultPage> createState() => _ProductResultPageState();
}

class _ProductResultPageState extends ConsumerState<ProductResultPage> {
  static const _sorts = [
    ('newest', 'Terbaru'),
    ('rating', 'Rating tertinggi'),
    ('price_asc', 'Harga terendah'),
    ('price_desc', 'Harga tertinggi'),
  ];
  String _sort = 'newest';

  @override
  Widget build(BuildContext context) {
    final args = (widget.query, _sort);
    final async = ref.watch(searchProductsProvider(args));

    return Column(
      children: [
        Container(
          color: AppColors.surface,
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final s in _sorts)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s.$2),
                    selected: _sort == s.$1,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _sort = s.$1),
                    selectedColor: AppColors.primary.withValues(alpha: 0.25),
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: _sort == s.$1
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: _sort == s.$1
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: AppColors.ink,
                    ),
                    visualDensity: VisualDensity.compact,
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
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Gagal memuat produk'),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () =>
                          ref.invalidate(searchProductsProvider(args)),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
            data: (products) {
              if (products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 52,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.query.isEmpty
                            ? 'Belum ada produk'
                            : 'Produk "${widget.query}" tidak ditemukan',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async =>
                    ref.refresh(searchProductsProvider(args).future),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        child: Text(
                          widget.query.isEmpty
                              ? '${products.length} produk'
                              : '${products.length} produk untuk "${widget.query}"',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
                      sliver: SliverGrid.builder(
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
                            image: p.imageUrl ?? p.image,
                            rating: p.averageRating,
                            ratingCount: p.ratingCount,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
