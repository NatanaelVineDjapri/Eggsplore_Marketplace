import 'package:eggsplore/model/like_model.dart';
import 'package:eggsplore/model/product.dart';
import 'package:eggsplore/service/like_service.dart';
import 'package:eggsplore/service/user_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final likeServiceProvider = Provider<LikeService>((ref) => LikeService());

// State provider
final likeStateProvider = StateNotifierProvider<LikeNotifier, Map<int, Like>>((ref) {
  final service = ref.watch(likeServiceProvider);
  return LikeNotifier(service, ref);
});


class LikeNotifier extends StateNotifier<Map<int, Like>> {
  final LikeService service;
  final Ref ref;

  LikeNotifier(this.service, this.ref) : super({});

  Like? getLike(int productId) => state[productId];

  /// Tandai produk sebagai disukai bila belum ada di state (dari daftar wishlist).
  void seedLiked(Iterable<int> productIds) {
    final next = {...state};
    var changed = false;
    for (final id in productIds) {
      if (!next.containsKey(id)) {
        next[id] = Like(productId: id, totalLikes: 0, userLiked: true);
        changed = true;
      }
    }
    if (changed) state = next;
  }

  Future<void> toggleLike(int productId) async {
    try {
      final token = await UserService.getToken();
      if (token == null || token.isEmpty) throw Exception('User not logged in');

      final updatedLike = await service.toggleLike(productId, token);
      if (updatedLike != null) {
        state = {...state, productId: updatedLike};
        ref.invalidate(likedProductsProvider);
      }
    } catch (e) {
      // FIX PENTING: Logging yang lebih informatif
      print('🔥 Toggle Like FAILED: $e'); 
      // Anda bisa menambahkan SnackBar di sini untuk memberitahu user
    }
  }
}

final likedProductsProvider = FutureProvider<List<Product>>((ref) async {
  final service = LikeService();
  return service.fetchLikedProducts();
});