import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/model/order_item.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:eggsplore/pages/profile/write_review_page.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/orders/order_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Satu produk dari pesanan selesai beserta pesanan induknya.
class _Entry {
  final Order order;
  final OrderItem item;
  _Entry(this.order, this.item);
}

/// Ulasan: produk dari pesanan selesai yang belum / sudah diulas.
class ReviewsPage extends ConsumerWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider('completed'));
    final entries = orders.whenData(
      (list) => [
        for (final o in list)
          for (final i in o.items) _Entry(o, i),
      ],
    );

    Future<void> refresh() async =>
        ref.refresh(ordersProvider('completed').future);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: orderAppBar(
          context,
          'Ulasan Saya',
          bottom: const TabBar(
            labelColor: AppColors.ink,
            unselectedLabelColor: AppColors.muted,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            tabs: [
              Tab(text: 'Belum Diulas'),
              Tab(text: 'Sudah Diulas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AsyncOrderList<_Entry>(
              value: entries.whenData(
                (l) => l.where((e) => !e.item.isReviewed).toList(),
              ),
              onRefresh: refresh,
              summaryText: (n) => '$n produk menunggu ulasanmu',
              summaryIcon: Icons.rate_review_outlined,
              emptyIcon: Icons.rate_review_outlined,
              emptyTitle: 'Tidak ada yang perlu diulas',
              emptySubtitle:
                  'Produk dari pesanan yang sudah selesai akan muncul di sini.',
              itemBuilder: (e) => _ReviewCard(
                entry: e,
                footer: _RateNow(
                  onRate: (stars) => openWriteReviewItem(
                    context,
                    ref,
                    e.item,
                    initialRating: stars,
                  ),
                ),
              ),
            ),
            AsyncOrderList<_Entry>(
              value: entries.whenData(
                (l) => l.where((e) => e.item.isReviewed).toList(),
              ),
              onRefresh: refresh,
              summaryText: (n) => '$n ulasan sudah kamu kirim',
              summaryIcon: Icons.star_rounded,
              emptyIcon: Icons.star_border_rounded,
              emptyTitle: 'Belum ada ulasan',
              emptySubtitle: 'Ulasan yang sudah kamu kirim tampil di sini.',
              itemBuilder: (e) => _ReviewCard(
                entry: e,
                footer: _ReviewResult(review: e.item.review!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final _Entry entry;
  final Widget footer;
  const _ReviewCard({required this.entry, required this.footer});

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final order = entry.order;
    final finished = order.updatedAt ?? order.createdAt;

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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 17,
                color: AppColors.ink,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.shopName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 15,
                color: AppColors.success,
              ),
              const SizedBox(width: 4),
              const Text(
                'Pesanan selesai',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OrderItemRow(item: item),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '#${order.id} · Selesai ${formatDate(finished, withTime: false)}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
              ),
              Text(
                'Total (${item.quantity} produk)  ',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              Text(
                formatRupiah(item.subtotal),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.price,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.border),
          ),
          footer,
        ],
      ),
    );
  }
}

/// Bintang yang bisa diketuk: langsung membuka form dengan nilai itu.
class _RateNow extends StatelessWidget {
  final ValueChanged<int> onRate;
  const _RateNow({required this.onRate});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bagaimana produk ini?',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        const Text(
          'Ulasanmu membantu pembeli lain memilih produk.',
          style: TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              GestureDetector(
                onTap: () => onRate(i),
                child: const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.star_outline_rounded,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
              ),
            const Spacer(),
            OrderActionButton(
              label: 'Tulis Ulasan',
              primary: true,
              onTap: () => onRate(5),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReviewResult extends StatelessWidget {
  final OrderItemReview review;
  const _ReviewResult({required this.review});

  @override
  Widget build(BuildContext context) {
    final hasText = review.ulasan != null && review.ulasan!.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= review.rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 18,
                  color: i <= review.rating
                      ? AppColors.primary
                      : AppColors.border,
                ),
              const Spacer(),
              if (review.createdAt != null)
                Text(
                  formatDate(review.createdAt!, withTime: false),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
            ],
          ),
          if (hasText) ...[
            const SizedBox(height: 6),
            Text(
              review.ulasan!,
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }
}
