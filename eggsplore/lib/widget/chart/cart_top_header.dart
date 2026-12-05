import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/chart/remove_shop_dialog.dart';
import 'package:flutter/material.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';

/// Header satu toko di keranjang: badge toko, nama toko,
/// chevron, dan tombol "Ubah".
class CartShopHeader extends StatelessWidget {
  final String shopName;
  final CartNotifier cartNotifier;
  final int badgeIndex;

  const CartShopHeader({
    super.key,
    required this.shopName,
    required this.cartNotifier,
    this.badgeIndex = 0,
  });

  void _showShopActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.delete_sweep_outlined,
                color: AppColors.danger,
              ),
              title: Text('Hapus semua barang dari $shopName'),
              onTap: () {
                Navigator.of(ctx).pop();
                showRemoveShopConfirmationDialog(
                  context: context,
                  shopName: shopName,
                  cartNotifier: cartNotifier,
                  primaryColor: AppColors.danger,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.close, color: AppColors.muted),
              title: const Text('Batal'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          _ShopBadge(index: badgeIndex),
          const SizedBox(width: 6),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    shopName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => _showShopActions(context),
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                'Ubah',
                style: TextStyle(fontSize: 13, color: AppColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge kecil di depan nama toko, warnanya berganti mengikuti urutan toko.
class _ShopBadge extends StatelessWidget {
  final int index;

  const _ShopBadge({required this.index});

  // (label, warna latar, warna teks) - memakai palet brand app.
  static final _badges = [
    ('Mall', AppColors.ink, Colors.white),
    ('Star+', AppColors.primary, AppColors.ink),
    ('Star', AppColors.primary.withValues(alpha: 0.25), AppColors.ink),
  ];

  @override
  Widget build(BuildContext context) {
    final badge = _badges[index % _badges.length];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: badge.$2,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        badge.$1,
        style: TextStyle(
          color: badge.$3,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}
