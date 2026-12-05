import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/pages/profile/write_review_page.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:eggsplore/widget/orders/order_actions.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Detail satu pesanan dari backend: status, alamat, produk, rincian bayar.
class OrderDetailPage extends ConsumerWidget {
  final int orderId;
  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orderDetailProvider(orderId));
    final actions = OrderActions(context, ref);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Detail Pesanan'),
      body: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e.toString().replaceFirst('Exception: ', '')),
              const SizedBox(height: 12),
              OrderActionButton(
                label: 'Coba lagi',
                primary: true,
                onTap: () => ref.invalidate(orderDetailProvider(orderId)),
              ),
            ],
          ),
        ),
        data: (o) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.refresh(orderDetailProvider(orderId).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              _StatusBanner(order: o, onTrack: () => actions.openTracking(o)),
              const SizedBox(height: 10),
              _Section(
                icon: Icons.location_on_outlined,
                title: 'Alamat Pengiriman',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${o.receiverName}${o.receiverPhone != null ? '  |  ${o.receiverPhone}' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      o.shippingAddress ?? '-',
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _Section(
                icon: Icons.storefront_outlined,
                title: o.items.isNotEmpty ? o.items.first.shopName : 'Produk',
                child: Column(
                  children: [
                    for (var i = 0; i < o.items.length; i++) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: AppColors.border),
                        ),
                      OrderItemRow(
                        item: o.items[i],
                        trailing: o.isCompleted
                            ? (o.items[i].isReviewed
                                  ? Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 15,
                                          color: AppColors.primary,
                                        ),
                                        Text(
                                          ' Diulas ${o.items[i].review!.rating}/5',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Align(
                                      alignment: Alignment.centerRight,
                                      child: OrderActionButton(
                                        label: 'Beri Ulasan',
                                        primary: true,
                                        onTap: () async {
                                          await openWriteReviewItem(
                                            context,
                                            ref,
                                            o.items[i],
                                          );
                                          ref.invalidate(
                                            orderDetailProvider(orderId),
                                          );
                                        },
                                      ),
                                    ))
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _Section(
                icon: Icons.receipt_long_outlined,
                title: 'Rincian Pembayaran',
                child: Column(
                  children: [
                    _line('Metode Pembayaran', o.isCod ? 'Bayar di Tempat (COD)' : 'EggsplorePay'),
                    _line('Subtotal Produk', formatRupiah(o.itemsSubtotal)),
                    _line('Ongkos Kirim', formatRupiah(o.shippingFee)),
                    _line('Biaya Layanan', formatRupiah(o.serviceFee)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    _line(
                      'Total Pesanan',
                      formatRupiah(o.totalAmount),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _Section(
                icon: Icons.info_outline_rounded,
                title: 'Info Pesanan',
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'No. Pesanan',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        Text(
                          'EGG-${o.id.toString().padLeft(6, '0')}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: 'EGG-${o.id.toString().padLeft(6, '0')}',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nomor pesanan disalin'),
                                behavior: SnackBarBehavior.floating,
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.copy_rounded,
                            size: 15,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _line('Waktu Pemesanan', formatDate(o.createdAt)),
                  ],
                ),
              ),
              if (kDebugMode && (o.inProcess || o.isShipped)) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => actions.advance(o),
                  icon: const Icon(Icons.fast_forward_rounded, size: 18),
                  label: const Text('Simulasi: majukan status (penjual/kurir)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.muted,
                    side: const BorderSide(color: AppColors.border),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: async.maybeWhen(
        data: (o) => _BottomActions(order: o, actions: actions),
        orElse: () => null,
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 13.5 : 12.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
              color: bold ? AppColors.ink : AppColors.muted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 12.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: bold ? AppColors.price : AppColors.ink,
          ),
        ),
      ],
    ),
  );
}

class _StatusBanner extends StatelessWidget {
  final Order order;
  final VoidCallback onTrack;
  const _StatusBanner({required this.order, required this.onTrack});

  String get _hint {
    switch (order.status) {
      case 'pending':
        return 'Menunggu penjual mengonfirmasi pesananmu. Bayar saat barang tiba.';
      case 'paid':
        return 'Pembayaran diterima. Penjual akan segera mengemas pesananmu.';
      case 'on_process':
        return 'Pesananmu sedang dikemas oleh penjual.';
      case 'sent':
        return 'Pesananmu sedang dalam perjalanan.';
      case 'delivered':
        return 'Pesanan sudah tiba. Konfirmasi jika sudah kamu terima.';
      case 'completed':
        return 'Terima kasih sudah berbelanja!';
      default:
        return 'Pesanan ini sudah dibatalkan.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = OrderStatusStyle.of(order);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(s.icon, color: s.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.label,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _hint,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          if (!order.isCanceled)
            IconButton(
              tooltip: 'Lacak pesanan',
              onPressed: onTrack,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: AppColors.ink),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final Order order;
  final OrderActions actions;
  const _BottomActions({required this.order, required this.actions});

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[
      if (order.canCancel)
        OrderActionButton(label: 'Batalkan', onTap: () => actions.cancel(order)),
      if (order.isShipped)
        OrderActionButton(label: 'Lacak', onTap: () => actions.openTracking(order)),
      if (order.canConfirmReceived)
        OrderActionButton(
          label: 'Pesanan Diterima',
          primary: true,
          onTap: () => actions.confirmReceived(order),
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              buttons[i],
            ],
          ],
        ),
      ),
    );
  }
}
