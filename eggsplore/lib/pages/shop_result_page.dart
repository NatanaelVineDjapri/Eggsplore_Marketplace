import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/provider/shop_provider.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:eggsplore/widget/shop_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Daftar toko hasil pencarian (kata kunci kosong = semua toko).
class ShopResultPage extends ConsumerWidget {
  final String query;

  const ShopResultPage({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(searchShopsProvider(query));

    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Gagal memuat toko'),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => ref.invalidate(searchShopsProvider(query)),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ),
      data: (shops) {
        if (shops.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: 52,
                  color: AppColors.muted,
                ),
                const SizedBox(height: 8),
                Text(
                  query.isEmpty
                      ? 'Belum ada toko'
                      : 'Toko "$query" tidak ditemukan',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.refresh(searchShopsProvider(query).future),
          child: ListView.separated(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: shops.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: AppColors.border),
            itemBuilder: (_, i) => ShopCard(shop: shops[i]),
          ),
        );
      },
    );
  }
}

/// Halaman penuh "Toko Pilihan" (dibuka dari beranda).
class ShopListPage extends StatelessWidget {
  const ShopListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Toko Pilihan'),
      body: const ShopResultPage(query: ''),
    );
  }
}
