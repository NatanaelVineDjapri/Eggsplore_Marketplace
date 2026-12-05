import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/pages/profile/write_review_page.dart';
import 'package:eggsplore/widget/orders/order_actions.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riwayat transaksi: semua pesanan, bisa difilter per status.
class TransactionPage extends ConsumerStatefulWidget {
  const TransactionPage({super.key});

  @override
  ConsumerState<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends ConsumerState<TransactionPage> {
  static const _filters = <(String?, String)>[
    (null, 'Semua'),
    ('process', 'Diproses'),
    ('sent', 'Dikirim'),
    ('completed', 'Selesai'),
    ('canceled', 'Dibatalkan'),
  ];

  String? _group;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider(_group));
    final actions = OrderActions(context, ref);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Riwayat Transaksi'),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final (value, label) = _filters[i];
                final selected = _group == value;
                return GestureDetector(
                  onTap: () => setState(() => _group = value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withValues(alpha: 0.16)
                          : AppColors.canvas,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: AsyncOrderList<Order>(
              value: orders,
              onRefresh: () async => ref.refresh(ordersProvider(_group).future),
              summaryText: (n) => '$n transaksi',
              summaryIcon: Icons.receipt_long_outlined,
              emptyIcon: Icons.receipt_long_outlined,
              emptyTitle: 'Belum ada transaksi',
              emptySubtitle: 'Pesanan yang kamu buat akan muncul di sini.',
              itemBuilder: (o) => OrderCard(
                order: o,
                onTap: () => actions.openDetail(o),
                actions: [
                  if (o.canCancel)
                    OrderActionButton(
                      label: 'Batalkan',
                      onTap: () => actions.cancel(o),
                    ),
                  if (o.isShipped)
                    OrderActionButton(
                      label: 'Pesanan Diterima',
                      primary: true,
                      onTap: () => actions.confirmReceived(o),
                    ),
                  if (o.unreviewedCount > 0)
                    OrderActionButton(
                      label: 'Beri Ulasan',
                      primary: true,
                      onTap: () => openWriteReview(context, ref, o),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
