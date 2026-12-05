import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:eggsplore/model/cart_item.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/checkout_page.dart';
import 'package:eggsplore/widget/chart/cart_checkbox.dart';

/// Bar bawah keranjang: pilih semua, total harga, tombol Checkout.
class CartBottomBar extends StatelessWidget {
  final double totalPrice;
  final List<CartItem> selectedItems;
  final bool allSelected;
  final ValueChanged<bool> onToggleSelectAll;

  const CartBottomBar({
    super.key,
    required this.totalPrice,
    required this.selectedItems,
    required this.allSelected,
    required this.onToggleSelectAll,
  });

  static final NumberFormat _rupiah = NumberFormat('#,###', 'id_ID');

  @override
  Widget build(BuildContext context) {
    final enabled = selectedItems.isNotEmpty;
    // Jumlah barang = total kuantitas dari semua item terpilih.
    final totalQty = selectedItems.fold<int>(0, (s, i) => s + i.quantity);

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 8, 12, 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          CartCheckbox(value: allSelected, onChanged: onToggleSelectAll),
          const Text(
            'Semua',
            style: TextStyle(fontSize: 13, color: AppColors.ink),
          ),
          const Spacer(),
          Text(
            'Rp${_rupiah.format(totalPrice)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink,
                disabledBackgroundColor: AppColors.primary.withValues(
                  alpha: 0.4,
                ),
                disabledForegroundColor: AppColors.ink.withValues(alpha: 0.5),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: enabled
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              CheckoutPage(itemsToCheckout: selectedItems),
                        ),
                      );
                    }
                  : null,
              child: Text(
                'Checkout ($totalQty)',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris info jumlah produk terpilih + switch pilih semua.
class CartSelectionInfo extends StatelessWidget {
  final int selectedCount;
  final bool allSelected;
  final ValueChanged<bool> onToggleSelectAll;

  const CartSelectionInfo({
    super.key,
    required this.selectedCount,
    required this.allSelected,
    required this.onToggleSelectAll,
  });

  @override
  Widget build(BuildContext context) {
    final label = selectedCount == 0
        ? 'Tidak ada produk yang dipilih'
        : allSelected
        ? 'Semua produk dipilih'
        : '$selectedCount produk dipilih';

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 0, 4, 0),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppColors.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: allSelected,
              onChanged: onToggleSelectAll,
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.primary,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFBDBDBD),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
