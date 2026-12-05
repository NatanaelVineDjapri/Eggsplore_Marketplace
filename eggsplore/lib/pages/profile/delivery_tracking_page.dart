import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lacak pesanan: linimasa dibentuk dari status pesanan di backend.
class DeliveryTrackingPage extends ConsumerWidget {
  final int orderId;
  const DeliveryTrackingPage({super.key, required this.orderId});

  static const _steps = <(String, String, IconData)>[
    ('Pesanan dibuat', 'Pesananmu sudah kami terima.', Icons.receipt_long_outlined),
    ('Pesanan dikonfirmasi', 'Pembayaran / konfirmasi pesanan berhasil.', Icons.verified_outlined),
    ('Sedang dikemas', 'Penjual menyiapkan pesananmu.', Icons.inventory_2_outlined),
    ('Dalam pengiriman', 'Kurir sedang mengantar pesananmu.', Icons.local_shipping_outlined),
    ('Tiba di tujuan', 'Pesanan sudah sampai di alamatmu.', Icons.home_outlined),
    ('Pesanan selesai', 'Pesanan sudah kamu terima.', Icons.check_circle_outline_rounded),
  ];

  /// Indeks langkah terakhir yang sudah tercapai.
  int _reached(Order o) {
    switch (o.status) {
      case 'pending':
        return 0;
      case 'paid':
        return 1;
      case 'on_process':
        return 2;
      case 'sent':
        return 3;
      case 'delivered':
        return 4;
      case 'completed':
        return 5;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Lacak Pesanan'),
      body: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) =>
            Center(child: Text(e.toString().replaceFirst('Exception: ', ''))),
        data: (o) {
          final reached = _reached(o);
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_shipping_outlined, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'EGG-${o.id.toString().padLeft(6, '0')}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Kurir Eggsplore · ${o.receiverName}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(o),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: o.isCanceled
                    ? const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text('Pesanan ini dibatalkan.'),
                      )
                    : Column(
                        children: [
                          for (var i = _steps.length - 1; i >= 0; i--)
                            _TimelineTile(
                              title: _steps[i].$1,
                              subtitle: _steps[i].$2,
                              icon: _steps[i].$3,
                              done: i <= reached,
                              current: i == reached,
                              isLast: i == 0,
                              time: i == 0
                                  ? formatDate(o.createdAt)
                                  : (i == reached && o.updatedAt != null
                                        ? formatDate(o.updatedAt!)
                                        : null),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool done;
  final bool current;
  final bool isLast;
  final String? time;

  const _TimelineTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.done,
    required this.current,
    required this.isLast,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.ink : AppColors.muted.withValues(alpha: 0.6);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: current
                        ? AppColors.primary
                        : (done ? AppColors.primary.withValues(alpha: 0.25) : AppColors.canvas),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: done ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: done ? AppColors.muted : color,
                    ),
                  ),
                  if (time != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      time!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
