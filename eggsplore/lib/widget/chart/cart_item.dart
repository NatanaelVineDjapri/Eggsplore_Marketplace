import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/chart/cart_checkbox.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:eggsplore/model/cart_item.dart';

/// Satu baris barang di keranjang (gaya Shopee):
/// checkbox bulat, foto, nama, harga, dan stepper jumlah.
class CartItemWidget extends StatelessWidget {
  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;
  final ValueChanged<bool?> onToggleSelect;

  const CartItemWidget({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
    required this.onToggleSelect,
  });

  static final NumberFormat _rupiah = NumberFormat('#,###', 'id_ID');

  Widget _stepButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        width: 26,
        height: 26,
        child: Icon(icon, size: 14, color: AppColors.ink),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onToggleSelect(!item.isSelected),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CartCheckbox(value: item.isSelected, onChanged: onToggleSelect),
            const SizedBox(width: 2),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: item.image != null && item.image!.isNotEmpty
                    ? Image.network(
                        item.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.muted,
                            ),
                      )
                    : const Icon(
                        Icons.image_outlined,
                        size: 30,
                        color: AppColors.muted,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 80,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              color: AppColors.ink,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Rp${_rupiah.format(item.price)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Stepper jumlah ala Shopee.
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _stepButton(Icons.remove_rounded, () {
                          if (item.quantity > 1) {
                            onQuantityChanged(item.quantity - 1);
                          } else {
                            onRemove();
                          }
                        }),
                        Container(
                          width: 30,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            border: Border.symmetric(
                              vertical: BorderSide(color: AppColors.border),
                            ),
                          ),
                          child: Text(
                            item.quantity.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        _stepButton(Icons.add_rounded, () {
                          onQuantityChanged(item.quantity + 1);
                        }),
                      ],
                    ),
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
