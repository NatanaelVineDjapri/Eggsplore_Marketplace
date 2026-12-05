import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/service/order_service.dart';

final orderServiceProvider = Provider((ref) => OrderService());

/// Daftar pesanan per kelompok: null (semua), process, sent, completed, canceled.
/// autoDispose supaya selalu segar saat halaman dibuka lagi.
final ordersProvider = FutureProvider.autoDispose.family<List<Order>, String?>((
  ref,
  group,
) {
  return ref.read(orderServiceProvider).getOrders(group: group);
});

final orderDetailProvider = FutureProvider.autoDispose.family<Order, int>((
  ref,
  id,
) {
  return ref.read(orderServiceProvider).getOrderDetail(id);
});

final orderSummaryProvider = FutureProvider.autoDispose<OrderSummary>((ref) {
  return ref.read(orderServiceProvider).getSummary();
});
