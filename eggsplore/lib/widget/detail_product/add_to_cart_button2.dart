import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/product.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddToCartButtonProduct extends ConsumerWidget {
  final Product product;
  final Color color;

  const AddToCartButtonProduct({
    super.key,
    required this.product,
    required this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outOfStock = product.stock == 0;
    return Expanded(
      flex: 3,
      child: SizedBox(
        height: 48,
        child: OutlinedButton.icon(
          onPressed: outOfStock
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await ref.read(cartProvider.notifier).addItem(product.id, 1);
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            "${product.name} ditambahkan ke keranjang",
                          ),
                          backgroundColor: AppColors.ink,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text("Gagal: $e"),
                        backgroundColor: AppColors.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
          icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
          label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Keranjang', maxLines: 1)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.ink,
            side: const BorderSide(color: AppColors.primary, width: 1.6),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }
}
