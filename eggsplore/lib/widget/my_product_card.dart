import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/detail_product_page.dart';
import 'package:eggsplore/pages/provider/product_provider.dart';
import 'package:eggsplore/service/product_service.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kartu produk milik penjual: gambar, nama, harga, stok, dan tombol hapus.
class MyProductCard extends ConsumerWidget {
  final int productId;
  final String name;
  final double price;
  final String? image;
  final int stock;

  const MyProductCard({
    super.key,
    required this.productId,
    required this.name,
    required this.price,
    this.image,
    this.stock = 0,
  });

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('"$name" akan dihapus dari tokomu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ProductService.deleteProduct(productId);
      ref.invalidate(myProductsProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Produk berhasil dihapus')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasImage = image != null && image!.isNotEmpty;
    final empty = stock <= 0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailProductPage(productId: productId),
        ),
      ),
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
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: AppColors.canvas,
                    child: hasImage
                        ? Image.network(
                            image!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Center(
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
                  if (empty)
                    Container(
                      color: Colors.black.withValues(alpha: 0.45),
                      alignment: Alignment.center,
                      child: const Text(
                        'Stok habis',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 4, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    formatRupiah(price),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.price,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Stok $stock',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: empty ? AppColors.danger : AppColors.muted,
                            fontWeight: empty
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _delete(context, ref),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppColors.danger,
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
    );
  }
}
