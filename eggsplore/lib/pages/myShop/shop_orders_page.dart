import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/pages/myShop/order_storage.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:eggsplore/widget/shop_order_card.dart';
import 'package:flutter/material.dart';

/// Pesanan masuk untuk penjual. Data contoh (belum ada endpoint pesanan toko).
class ShopOrdersPage extends StatefulWidget {
  const ShopOrdersPage({super.key});

  @override
  State<ShopOrdersPage> createState() => _ShopOrdersPageState();
}

class _ShopOrdersPageState extends State<ShopOrdersPage> {
  final List<Map<String, dynamic>> orders = [
    {
      'username': 'johndoe_12',
      'productName': 'Smile T-Shirt XL',
      'quantity': 1,
      'price': 79000,
      'image': AppImages.smile,
    },
    {
      'username': 'sarah_lee',
      'productName': 'Classic Shirt',
      'quantity': 1,
      'price': 99000,
      'image': AppImages.baju,
    },
    {
      'username': 'yuna88',
      'productName': 'Casual Brown Shirt',
      'quantity': 1,
      'price': 89000,
      'image': AppImages.marco,
    },
  ];

  void _send(int index) {
    final sent = orders[index];
    setState(() {
      OrderStorage.completedOrders.add(sent);
      orders.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pesanan ${sent['username']} ditandai selesai'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Pesanan Toko'),
      body: orders.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 52,
                    color: AppColors.muted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada pesanan masuk',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              children: [
                Container(
                  color: AppColors.surface,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        size: 18,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${orders.length} pesanan perlu dikirim',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < orders.length; i++)
                  ShopOrderCard(
                    order: orders[i],
                    statusLabel: 'Perlu dikirim',
                    statusColor: AppColors.price,
                    action: FilledButton(
                      onPressed: () => _send(i),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.ink,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Kirim'),
                    ),
                  ),
              ],
            ),
    );
  }
}
