import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/model/order_item.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:eggsplore/widget/recommendation_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatDate(DateTime d, {bool withTime = true}) {
  final l = d.toLocal();
  final date = '${l.day} ${_months[l.month - 1]} ${l.year}';
  if (!withTime) return date;
  final hh = l.hour.toString().padLeft(2, '0');
  final mm = l.minute.toString().padLeft(2, '0');
  return '$date, $hh:$mm';
}

/// Label + warna status pesanan.
class OrderStatusStyle {
  final String label;
  final Color color;
  final IconData icon;
  const OrderStatusStyle(this.label, this.color, this.icon);

  /// Keterangan singkat status untuk pembeli.
  static String hint(Order o) {
    switch (o.status) {
      case 'pending':
        return 'Menunggu penjual mengonfirmasi. Bayar saat barang tiba.';
      case 'paid':
        return 'Pembayaran diterima, penjual akan segera mengemas.';
      case 'on_process':
        return 'Pesananmu sedang dikemas oleh penjual.';
      case 'sent':
        return 'Pesanan sedang dalam perjalanan ke alamatmu.';
      case 'delivered':
        return 'Pesanan sudah tiba. Konfirmasi jika sudah diterima.';
      case 'completed':
        return 'Pesanan selesai. Jangan lupa beri ulasan!';
      default:
        return 'Pesanan ini sudah dibatalkan.';
    }
  }

  static OrderStatusStyle of(Order o) {
    switch (o.status) {
      case 'pending':
        return const OrderStatusStyle(
          'Menunggu Konfirmasi',
          Color(0xFFB26A00),
          Icons.hourglass_top_rounded,
        );
      case 'paid':
        return const OrderStatusStyle(
          'Sudah Dibayar',
          Color(0xFFB26A00),
          Icons.payments_outlined,
        );
      case 'on_process':
        return const OrderStatusStyle(
          'Sedang Dikemas',
          Color(0xFFB26A00),
          Icons.inventory_2_outlined,
        );
      case 'sent':
        return const OrderStatusStyle(
          'Dalam Pengiriman',
          Color(0xFF1565C0),
          Icons.local_shipping_outlined,
        );
      case 'delivered':
        return const OrderStatusStyle(
          'Tiba di Tujuan',
          Color(0xFF1565C0),
          Icons.home_outlined,
        );
      case 'completed':
        return const OrderStatusStyle(
          'Selesai',
          AppColors.success,
          Icons.check_circle_outline_rounded,
        );
      default:
        return const OrderStatusStyle(
          'Dibatalkan',
          AppColors.danger,
          Icons.cancel_outlined,
        );
    }
  }
}

class StatusChip extends StatelessWidget {
  final Order order;
  const StatusChip(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = OrderStatusStyle.of(order);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: s.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        s.label,
        style: TextStyle(
          color: s.color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Gambar produk persegi dengan placeholder.
class OrderThumb extends StatelessWidget {
  final String? url;
  final double size;
  const OrderThumb({super.key, this.url, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: size,
        height: size,
        color: AppColors.canvas,
        child: url != null && url!.isNotEmpty
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.muted,
                ),
              )
            : const Icon(Icons.image_outlined, color: AppColors.muted),
      ),
    );
  }
}

class OrderItemRow extends StatelessWidget {
  final OrderItem item;
  final Widget? trailing;
  const OrderItemRow({super.key, required this.item, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrderThumb(url: item.productImage),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.25,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    formatRupiah(item.priceAtPurchase),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.price,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'x${item.quantity}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              if (trailing != null) ...[const SizedBox(height: 6), trailing!],
            ],
          ),
        ),
      ],
    );
  }
}

/// Tombol aksi kecil pada kartu pesanan.
class OrderActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;
  const OrderActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: primary
          ? FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    );
  }
}

/// Kartu satu pesanan: header toko + status, daftar item, keterangan status,
/// total, dan tombol aksi.
class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final List<Widget> actions;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final shop = order.items.isNotEmpty ? order.items.first.shopName : 'Toko';
    final qty = order.items.fold<int>(0, (s, i) => s + i.quantity);
    final style = OrderStatusStyle.of(order);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: toko + status
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 17,
                    color: AppColors.ink,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      shop,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(style.icon, size: 15, color: style.color),
                  const SizedBox(width: 4),
                  Text(
                    style.label,
                    style: TextStyle(
                      color: style.color,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Daftar produk
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  for (var i = 0; i < order.items.length && i < 2; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    OrderItemRow(item: order.items[i]),
                  ],
                  if (order.items.length > 2) ...[
                    const SizedBox(height: 8),
                    Text(
                      '+${order.items.length - 2} produk lainnya',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Keterangan status
            Container(
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: style.color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      OrderStatusStyle.hint(order),
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.25,
                        color: style.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Total
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(
                children: [
                  Text(
                    '#${order.id} · ${formatDate(order.createdAt, withTime: false)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Total ($qty produk)  ',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    formatRupiah(order.totalAmount),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.price,
                    ),
                  ),
                ],
              ),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

/// Isi daftar async: loading, error + coba lagi, kosong, tarik-untuk-refresh.
/// Di bawah daftar selalu ada rekomendasi "You May Also Like".
class AsyncOrderList<T> extends StatelessWidget {
  final AsyncValue<List<T>> value;
  final Future<void> Function() onRefresh;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final Widget Function(T item) itemBuilder;

  /// Teks ringkasan di atas daftar, mis. "2 pesanan sedang diproses".
  final String Function(int count)? summaryText;
  final IconData summaryIcon;

  const AsyncOrderList({
    super.key,
    required this.value,
    required this.onRefresh,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.itemBuilder,
    this.summaryText,
    this.summaryIcon = Icons.inventory_2_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => _Message(
        icon: Icons.wifi_off_rounded,
        title: 'Gagal memuat',
        subtitle: e.toString().replaceFirst('Exception: ', ''),
        action: OrderActionButton(
          label: 'Coba lagi',
          primary: true,
          onTap: () => onRefresh(),
        ),
      ),
      data: (list) => RefreshIndicator(
        color: AppColors.primary,
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: _Message(
                  icon: emptyIcon,
                  title: emptyTitle,
                  subtitle: emptySubtitle,
                ),
              )
            else ...[
              if (summaryText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(summaryIcon, size: 17, color: AppColors.ink),
                      const SizedBox(width: 8),
                      Text(
                        summaryText!(list.length),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              for (final item in list) itemBuilder(item),
            ],
            const RecommendationSection(),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;
  const _Message({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: const Color(0xFFB26A00)),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      ),
    );
  }
}

/// AppBar putih bergaya marketplace untuk halaman pesanan.
PreferredSizeWidget orderAppBar(
  BuildContext context,
  String title, {
  PreferredSizeWidget? bottom,
}) {
  return AppBar(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.ink,
    elevation: 0,
    scrolledUnderElevation: 0.5,
    centerTitle: true,
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    ),
    bottom: bottom,
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = false,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: Text(message, style: const TextStyle(fontSize: 13.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text(
            'Batal',
            style: TextStyle(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: TextStyle(
              color: danger ? AppColors.danger : AppColors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
  return res ?? false;
}
