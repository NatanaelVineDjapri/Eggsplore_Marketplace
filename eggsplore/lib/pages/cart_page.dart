import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/chart/cart_item.dart';
import 'package:eggsplore/widget/chart/cart_bottom_bar.dart';
import 'package:eggsplore/widget/chart/cart_top_header.dart';
import 'package:eggsplore/widget/chart/cart_voucher_strip.dart';
import 'package:eggsplore/widget/chart/remove_item_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/model/cart_item.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(cartProvider.notifier).loadCart());
  }

  void _showVoucherMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur voucher akan segera tersedia'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showEditActions(CartNotifier cartNotifier) {
    final selected = cartNotifier.selectedItems;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.danger,
              ),
              title: Text(
                selected.isEmpty
                    ? 'Hapus produk terpilih'
                    : 'Hapus ${selected.length} produk terpilih',
              ),
              enabled: selected.isNotEmpty,
              onTap: selected.isEmpty
                  ? null
                  : () {
                      Navigator.of(ctx).pop();
                      cartNotifier.removeSelectedItems();
                    },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_sweep_outlined,
                color: AppColors.danger,
              ),
              title: const Text('Hapus semua produk'),
              onTap: () {
                Navigator.of(ctx).pop();
                cartNotifier.toggleSelectAll(true);
                cartNotifier.removeSelectedItems();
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
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final selectedItems = cartNotifier.selectedItems;
    final totalPrice = cartNotifier.selectedTotalPrice;
    final allSelected = cartNotifier.allSelected;

    final Map<String, List<CartItem>> groupedItems = {};
    for (var item in cartItems) {
      groupedItems.putIfAbsent(item.shopName, () => []).add(item);
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 22, color: AppColors.ink),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, AppRoutes.homepage);
            }
          },
        ),
        title: Text(
          cartItems.isEmpty
              ? 'Keranjang Saya'
              : 'Keranjang Saya (${cartItems.length})',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _showEditActions(cartNotifier),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Ubah', style: TextStyle(fontSize: 13)),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Chat',
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  size: 22,
                  color: AppColors.ink,
                ),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.chat),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(minWidth: 14),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Text(
                    '1',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
      ),
      body: cartItems.isEmpty
          ? const _EmptyCart()
          : RefreshIndicator(
              onRefresh: () => cartNotifier.loadCart(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 8, bottom: 12),
                children: [
                  ...groupedItems.entries.indexed.map((entry) {
                    final index = entry.$1;
                    final shopEntry = entry.$2;
                    final shopName = shopEntry.key;
                    final items = shopEntry.value;

                    // Satu kartu per toko, dengan strip voucher di bawahnya.
                    return Container(
                      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CartShopHeader(
                            shopName: shopName,
                            cartNotifier: cartNotifier,
                            badgeIndex: index,
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                indent: 12,
                                endIndent: 12,
                                color: AppColors.border,
                              ),
                            CartItemWidget(
                              key: ValueKey(items[i].id),
                              item: items[i],
                              onQuantityChanged: (newQty) {
                                cartNotifier.updateItem(items[i].id, newQty);
                              },
                              onRemove: () => showRemoveItemConfirmationDialog(
                                context: context,
                                item: items[i],
                                primaryColor: AppColors.danger,
                                cartNotifier: cartNotifier,
                              ),
                              onToggleSelect: (_) =>
                                  cartNotifier.toggleSelect(items[i].id),
                            ),
                          ],
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                          CartVoucherStrip(
                            title: index.isEven
                                ? 'Tambah kode Voucher Toko'
                                : 'Tersedia Voucher Diskon s/d 50%',
                            showNewBadge: index.isOdd,
                            onTap: _showVoucherMessage,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
      bottomNavigationBar: cartItems.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...[
                    CartVoucherSummary(onTap: _showVoucherMessage),
                    CartSelectionInfo(
                      selectedCount: selectedItems.length,
                      allSelected: allSelected,
                      onToggleSelectAll: cartNotifier.toggleSelectAll,
                    ),
                    CartBottomBar(
                      totalPrice: totalPrice,
                      selectedItems: selectedItems,
                      allSelected: allSelected,
                      onToggleSelectAll: cartNotifier.toggleSelectAll,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Tampilan saat keranjang kosong.
class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 52,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Keranjangmu masih kosong',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Yuk cari barang yang kamu suka dan masukkan ke keranjang.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.homepage,
                (route) => false,
              ),
              child: const Text(
                'Mulai belanja',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
