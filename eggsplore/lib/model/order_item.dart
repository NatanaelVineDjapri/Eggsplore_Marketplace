/// Ulasan yang sudah diberikan pembeli untuk sebuah item pesanan.
class OrderItemReview {
  final int rating;
  final String? ulasan;
  final DateTime? createdAt;

  OrderItemReview({required this.rating, this.ulasan, this.createdAt});

  factory OrderItemReview.fromJson(Map<String, dynamic> json) {
    return OrderItemReview(
      rating: (json['rating'] as num).toInt(),
      ulasan: json['ulasan'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class OrderItem {
  final int id;
  final int orderId;
  final int? productId;
  final String productName;
  final String shopName;
  final double priceAtPurchase;
  final int quantity;
  final String? productImage;
  final OrderItemReview? review;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    required this.productName,
    required this.shopName,
    required this.priceAtPurchase,
    required this.quantity,
    this.productImage,
    this.review,
  });

  double get subtotal => priceAtPurchase * quantity;
  bool get isReviewed => review != null;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      productName: json['product_name'],
      shopName: json['shop_name'],
      priceAtPurchase: double.parse(json['price_at_purchase'].toString()),
      quantity: json['quantity'],
      productImage: json['product_image'] as String?,
      review: json['review'] is Map<String, dynamic>
          ? OrderItemReview.fromJson(json['review'])
          : null,
    );
  }
}
