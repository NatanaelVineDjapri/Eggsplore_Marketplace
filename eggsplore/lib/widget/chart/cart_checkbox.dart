import 'package:eggsplore/constants/colors.dart';
import 'package:flutter/material.dart';

/// Checkbox bulat: terisi warna brand (amber) saat dipilih.
class CartCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;
  final EdgeInsetsGeometry padding;

  const CartCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 20,
    this.padding = const EdgeInsets.all(6),
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      customBorder: const CircleBorder(),
      child: Padding(
        padding: padding,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value ? AppColors.primary : Colors.white,
            border: Border.all(
              color: value ? AppColors.primary : const Color(0xFFBDBDBD),
              width: 1.3,
            ),
          ),
          child: value
              ? Icon(Icons.check, size: size * 0.7, color: AppColors.ink)
              : null,
        ),
      ),
    );
  }
}
