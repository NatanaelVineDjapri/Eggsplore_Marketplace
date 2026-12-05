import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/chat_account_page.dart';
import 'package:flutter/material.dart';
import '../../model/product.dart';

/// Tombol chat penjual di bar bawah detail produk.
class ChatButtonProduct extends StatelessWidget {
  final Product product;
  final Color primaryColor;

  const ChatButtonProduct({
    super.key,
    required this.product,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailPage(
              userId: product.sellerId,
              username: product.shopName.isNotEmpty
                  ? product.shopName
                  : product.userName,
              product: product,
            ),
          ),
        );
      },
      child: Container(
        width: 52,
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.chat_bubble_outline_rounded,
          color: AppColors.ink,
          size: 22,
        ),
      ),
    );
  }
}
