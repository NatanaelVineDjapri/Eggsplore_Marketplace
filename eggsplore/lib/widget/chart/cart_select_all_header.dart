import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';
import 'package:eggsplore/model/cart_item.dart';

/// Baris "Pilih semua" + tombol hapus barang terpilih.
class CartSelectAllHeader extends StatelessWidget {
  final CartNotifier cartNotifier;
  final bool allSelected;
  final List<CartItem> selectedItems;
  final Color primaryColor;

  const CartSelectAllHeader({
    super.key,
    required this.cartNotifier,
    required this.allSelected,
    required this.selectedItems,
    required this.primaryColor,
  });

  void _confirmRemoveSelected(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Item Terpilih"),
        content: Text("Yakin hapus ${selectedItems.length} barang terpilih?"),
        actions: <Widget>[
          TextButton(
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
            onPressed: () {
              cartNotifier.removeSelectedItems();
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedItems.isNotEmpty;

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(4, 0, 12, 0),
      child: Row(
        children: [
          Checkbox(
            value: allSelected,
            activeColor: primaryColor,
            checkColor: AppColors.ink,
            side: const BorderSide(color: AppColors.muted, width: 1.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            visualDensity: VisualDensity.compact,
            onChanged: (val) => cartNotifier.toggleSelectAll(val ?? false),
          ),
          const Text(
            "Pilih semua",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: hasSelection
                ? () => _confirmRemoveSelected(context)
                : null,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: hasSelection ? Colors.red : AppColors.border,
            ),
            label: Text(
              hasSelection ? "Hapus (${selectedItems.length})" : "Hapus",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: hasSelection ? Colors.red : AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
