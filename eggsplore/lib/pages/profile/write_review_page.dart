import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/model/order_item.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Buka form ulasan untuk item pertama di pesanan yang belum diulas.
Future<void> openWriteReview(BuildContext context, WidgetRef ref, Order o) {
  final item = o.items.firstWhere(
    (i) => !i.isReviewed,
    orElse: () => o.items.first,
  );
  return openWriteReviewItem(context, ref, item);
}

Future<void> openWriteReviewItem(
  BuildContext context,
  WidgetRef ref,
  OrderItem item, {
  int initialRating = 5,
}) async {
  final done = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => WriteReviewPage(item: item, initialRating: initialRating),
    ),
  );
  if (done == true) {
    ref.invalidate(ordersProvider);
    ref.invalidate(orderSummaryProvider);
  }
}

/// Form ulasan: bintang 1-5 + komentar, dikirim ke backend.
class WriteReviewPage extends ConsumerStatefulWidget {
  final OrderItem item;
  final int initialRating;
  const WriteReviewPage({super.key, required this.item, this.initialRating = 5});

  @override
  ConsumerState<WriteReviewPage> createState() => _WriteReviewPageState();
}

class _WriteReviewPageState extends ConsumerState<WriteReviewPage> {
  static const _labels = ['Buruk', 'Kurang', 'Cukup', 'Bagus', 'Sangat Bagus'];
  final _controller = TextEditingController();
  late int _rating = widget.initialRating;
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _sending = true);
    try {
      final msg = await ref
          .read(orderServiceProvider)
          .submitReview(
            orderItemId: widget.item.id,
            rating: _rating,
            ulasan: _controller.text.trim().isEmpty
                ? null
                : _controller.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: orderAppBar(context, 'Beri Ulasan'),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _card,
            child: OrderItemRow(item: item),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _card,
            child: Column(
              children: [
                const Text(
                  'Bagaimana kualitas produk ini?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      GestureDetector(
                        onTap: () => setState(() => _rating = i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            i <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 42,
                            color: i <= _rating
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _labels[_rating - 1],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB26A00),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _card,
            child: TextField(
              controller: _controller,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(
                hintText: 'Ceritakan pengalamanmu dengan produk ini (opsional)',
                hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            height: 46,
            child: FilledButton(
              onPressed: _sending ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.ink,
                      ),
                    )
                  : const Text(
                      'Kirim Ulasan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration get _card => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.border),
  );
}
