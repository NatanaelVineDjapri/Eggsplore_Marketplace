import 'package:eggsplore/model/order_item.dart';

class Order {
  final int id;
  final int userId;
  final double totalAmount;
  final double itemsSubtotal;
  final double shippingFee;
  final double serviceFee;
  final String status;
  final String receiverName;
  final String? receiverPhone;
  final String? shippingAddress;
  final String paymentMethod;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Order({
    required this.id,
    required this.userId,
    required this.totalAmount,
    this.itemsSubtotal = 0,
    this.shippingFee = 0,
    this.serviceFee = 0,
    required this.status,
    required this.receiverName,
    this.receiverPhone,
    this.shippingAddress,
    this.paymentMethod = 'EggsplorePay',
    required this.items,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isCod => paymentMethod == 'COD';
  bool get inProcess =>
      status == 'pending' || status == 'paid' || status == 'on_process';
  bool get isShipped => status == 'sent' || status == 'delivered';
  bool get isCompleted => status == 'completed';
  bool get isCanceled => status == 'canceled' || status == 'cancelled';
  bool get canCancel => inProcess;
  bool get canConfirmReceived => isShipped;
  int get unreviewedCount =>
      isCompleted ? items.where((i) => !i.isReviewed).length : 0;

  static double _num(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0;

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemList = (json['items'] as List?) ?? const [];
    return Order(
      id: json['id'],
      userId: json['user_id'],
      totalAmount: _num(json['total_amount']),
      itemsSubtotal: _num(json['items_subtotal']),
      shippingFee: _num(json['shipping_fee']),
      serviceFee: _num(json['service_fee']),
      status: json['status'],
      receiverName: json['receiver_name'] ?? '',
      receiverPhone: json['receiver_phone'] as String?,
      shippingAddress: json['shipping_address'] as String?,
      paymentMethod: json['payment_method'] ?? 'EggsplorePay',
      items: itemList
          .map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}
