import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/orders/order_actions.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pesanan yang belum dikirim (menunggu, dibayar, dikemas).
class OnProcessPage extends ConsumerWidget {
  const OnProcessPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider('process'));
    final actions = OrderActions(context, ref);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Sedang Diproses'),
      body: AsyncOrderList<Order>(
        value: orders,
        onRefresh: () async => ref.refresh(ordersProvider('process').future),
        summaryText: (n) => '$n pesanan sedang disiapkan penjual',
        emptyIcon: Icons.inventory_2_outlined,
        emptyTitle: 'Tidak ada pesanan diproses',
        emptySubtitle: 'Pesanan yang sedang disiapkan penjual tampil di sini.',
        itemBuilder: (o) => OrderCard(
          order: o,
          onTap: () => actions.openDetail(o),
          actions: [
            OrderActionButton(
              label: 'Batalkan',
              onTap: () => actions.cancel(o),
            ),
            OrderActionButton(
              label: 'Lihat Detail',
              primary: true,
              onTap: () => actions.openDetail(o),
            ),
          ],
        ),
      ),
    );
  }
}
