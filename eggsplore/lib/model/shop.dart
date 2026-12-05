import 'package:eggsplore/helper/image_helper.dart';

class Shop {
  final int id;
  final int userId;
  final String name;
  final String description;
  final String image;
  final String address;
  final DateTime createdAt;
  final int productsCount;
  final int soldCount;
  final int ratingCount;
  final double averageRating;

  Shop({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.image,
    required this.address,
    required this.createdAt,
    this.productsCount = 0,
    this.soldCount = 0,
    this.ratingCount = 0,
    this.averageRating = 0,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      image: ImageHelper.getImageUrl(json['image']),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
      soldCount: (json['sold_count'] as num?)?.toInt() ?? 0,
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
    );
  }
}