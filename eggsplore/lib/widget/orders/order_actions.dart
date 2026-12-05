import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/pages/profile/delivery_tracking_page.dart';
import 'package:eggsplore/pages/profile/order_detail_page.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Aksi pesanan yang dipakai bersama oleh daftar & halaman detail.
class OrderActions {
  final BuildContext context;
  final WidgetRef ref;
  OrderActions(this.context, this.ref);

  void refreshAll({int? orderId}) {
    ref.invalidate(ordersProvider);
    ref.invalidate(orderSummaryProvider);
    if (orderId != null) ref.invalidate(orderDetailProvider(orderId));
  }

  void _snack(String msg, {bool error = false}) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: error ? AppColors.danger : AppColors.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _run(Order o, Future<String> Function() call) async {
    try {
      final msg = await call();
      refreshAll(orderId: o.id);
      _snack(msg);
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  void openDetail(Order o) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: o.id)),
    );
  }

  void openTracking(Order o) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DeliveryTrackingPage(orderId: o.id)),
    );
  }

  Future<void> cancel(Order o) async {
    final ok = await confirmDialog(
      context,
      title: 'Batalkan pesanan?',
      message: o.isCod
          ? 'Pesanan #${o.id} akan dibatalkan.'
          : 'Pesanan #${o.id} akan dibatalkan dan saldo EggsplorePay dikembalikan.',
      confirmLabel: 'Batalkan',
      danger: true,
    );
    if (!ok) return;
    await _run(o, () => ref.read(orderServiceProvider).cancelOrder(o.id));
  }

  Future<void> confirmReceived(Order o) async {
    final ok = await confirmDialog(
      context,
      title: 'Pesanan sudah diterima?',
      message: 'Pastikan semua produk sudah kamu terima dengan baik.',
      confirmLabel: 'Ya, diterima',
    );
    if (!ok) return;
    await _run(o, () => ref.read(orderServiceProvider).confirmReceived(o.id));
  }

  Future<void> advance(Order o) =>
      _run(o, () => ref.read(orderServiceProvider).advanceStatus(o.id));
}
