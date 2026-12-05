import 'package:eggsplore/constants/api_config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/order.dart';
import '../service/user_service.dart';

/// Ringkasan jumlah pesanan untuk halaman profil.
class OrderSummary {
  final int all;
  final int process;
  final int sent;
  final int toReview;

  const OrderSummary({
    this.all = 0,
    this.process = 0,
    this.sent = 0,
    this.toReview = 0,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
    all: (json['all'] as num?)?.toInt() ?? 0,
    process: (json['process'] as num?)?.toInt() ?? 0,
    sent: (json['sent'] as num?)?.toInt() ?? 0,
    toReview: (json['to_review'] as num?)?.toInt() ?? 0,
  );
}

class OrderService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await UserService.getToken();
    if (token == null) throw Exception("Token otorisasi tidak ditemukan.");
    return {
      "Authorization": "Bearer $token",
      "Accept": "application/json",
      if (json) "Content-Type": "application/json",
    };
  }

  String _message(http.Response r, String fallback) {
    try {
      final body = jsonDecode(r.body);
      if (body is Map && body['message'] != null) {
        return body['message'].toString();
      }
    } catch (_) {}
    return fallback;
  }

  /// [group]: null (semua) | process | sent | completed | canceled
  Future<List<Order>> getOrders({String? group}) async {
    final uri = Uri.parse(
      "$baseUrl/orders",
    ).replace(queryParameters: group == null ? null : {'group': group});
    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body)['data'] ?? [];
      return list.map((j) => Order.fromJson(j)).toList();
    }
    throw Exception(_message(response, "Gagal memuat pesanan."));
  }

  Future<Order> getOrderDetail(int orderId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/orders/$orderId"),
      headers: await _headers(),
    );
    if (response.statusCode == 200) {
      return Order.fromJson(jsonDecode(response.body)['data']);
    }
    throw Exception(_message(response, "Gagal memuat detail pesanan."));
  }

  Future<OrderSummary> getSummary() async {
    final response = await http.get(
      Uri.parse("$baseUrl/orders/summary"),
      headers: await _headers(),
    );
    if (response.statusCode == 200) {
      return OrderSummary.fromJson(jsonDecode(response.body));
    }
    throw Exception(_message(response, "Gagal memuat ringkasan."));
  }

  Future<String> _post(String path, String fallback, {Object? body}) async {
    final response = await http.post(
      Uri.parse("$baseUrl$path"),
      headers: await _headers(json: body != null),
      body: body == null ? null : jsonEncode(body),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return _message(response, fallback);
    }
    throw Exception(_message(response, fallback));
  }

  Future<String> cancelOrder(int id) =>
      _post("/orders/$id/cancel", "Gagal membatalkan pesanan.");

  Future<String> confirmReceived(int id) =>
      _post("/orders/$id/receive", "Gagal mengonfirmasi pesanan.");

  /// Simulasi penjual/kurir (hanya server mode local).
  Future<String> advanceStatus(int id) =>
      _post("/orders/$id/advance", "Gagal memperbarui status.");

  Future<String> submitReview({
    required int orderItemId,
    required int rating,
    String? ulasan,
  }) => _post(
    "/order-items/$orderItemId/review",
    "Gagal mengirim ulasan.",
    body: {'rating': rating, 'ulasan': ulasan},
  );
}
