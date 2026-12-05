import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/orders/order_actions.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pesanan yang sedang dalam perjalanan / sudah tiba.
class SentPage extends ConsumerWidget {
  const SentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider('sent'));
    final actions = OrderActions(context, ref);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Sedang Dikirim'),
      body: AsyncOrderList<Order>(
        value: orders,
        onRefresh: () async => ref.refresh(ordersProvider('sent').future),
        summaryText: (n) => '$n pesanan dalam perjalanan',
        summaryIcon: Icons.local_shipping_outlined,
        emptyIcon: Icons.local_shipping_outlined,
        emptyTitle: 'Belum ada pesanan dikirim',
        emptySubtitle: 'Pesanan yang sedang dalam perjalanan tampil di sini.',
        itemBuilder: (o) => OrderCard(
          order: o,
          onTap: () => actions.openDetail(o),
          actions: [
            OrderActionButton(
              label: 'Lacak',
              onTap: () => actions.openTracking(o),
            ),
            OrderActionButton(
              label: 'Pesanan Diterima',
              primary: true,
              onTap: () => actions.confirmReceived(o),
            ),
          ],
        ),
      ),
    );
  }
}
