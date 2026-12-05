import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';

/// Bar atas: kolom pencarian + tombol Keranjang + tombol Chat.
///
/// Tombol Keranjang punya badge jumlah barang. Set [showCart] ke false di
/// halaman yang barisnya sempit (mis. bersebelahan dengan tombol back).
class TopNavBar extends ConsumerStatefulWidget {
  final VoidCallback onChatTap;
  final ValueChanged<String>? onSearch;
  final bool showCart;

  /// Teks awal pada kolom pencarian (mis. kata kunci yang sedang dicari).
  final String? initialQuery;

  /// Opsional; default-nya membuka halaman keranjang.
  final VoidCallback? onCartTap;

  const TopNavBar({
    super.key,
    required this.onChatTap,
    this.onSearch,
    this.showCart = true,
    this.initialQuery,
    this.onCartTap,
  });

  @override
  ConsumerState<TopNavBar> createState() => _TopNavBarState();
}

class _TopNavBarState extends ConsumerState<TopNavBar> {
  late final TextEditingController _controller;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    // Muat keranjang supaya badge jumlah barang terisi.
    if (widget.showCart) {
      Future.microtask(() {
        if (mounted) ref.read(cartProvider.notifier).loadCart();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = widget.showCart ? ref.watch(cartProvider).length : 0;

    return Row(
      children: [
        // Search bar
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: widget.onSearch, // enter = trigger search
              decoration: const InputDecoration(
                hintText: "Cari produk, toko, atau kategori",
                border: InputBorder.none,
                icon: Icon(Icons.search, color: AppColors.primary),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        // Keranjang
        if (widget.showCart) ...[
          const SizedBox(width: 10),
          _NavIconButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: 'Keranjang',
            badgeCount: cartCount,
            onTap:
                widget.onCartTap ??
                () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
        ],

        // Chat
        const SizedBox(width: 10),
        _NavIconButton(
          icon: Icons.chat_bubble_outline,
          tooltip: 'Chat',
          onTap: widget.onChatTap,
        ),
      ],
    );
  }
}

/// Tombol ikon kotak putih (dipakai Keranjang & Chat supaya desainnya sama).
class _NavIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: AppColors.ink),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(minWidth: 18),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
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
