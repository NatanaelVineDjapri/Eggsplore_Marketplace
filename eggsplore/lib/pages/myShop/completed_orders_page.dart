import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/pages/myShop/order_storage.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:eggsplore/widget/shop_order_card.dart';
import 'package:flutter/material.dart';

/// Pesanan yang sudah ditandai selesai oleh penjual (data sesi ini).
class CompletedOrdersPage extends StatelessWidget {
  const CompletedOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final completed = OrderStorage.completedOrders;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Pesanan Selesai'),
      body: completed.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: 52,
                    color: AppColors.muted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada pesanan selesai',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              children: [
                for (final order in completed)
                  ShopOrderCard(
                    order: order,
                    statusLabel: 'Selesai',
                    statusColor: AppColors.success,
                  ),
              ],
            ),
    );
  }
}
