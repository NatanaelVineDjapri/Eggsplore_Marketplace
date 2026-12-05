import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/model/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/constants/sizes.dart';
import 'package:eggsplore/service/user_service.dart';
import 'package:eggsplore/widget/TopNavBar.dart';
import 'package:eggsplore/widget/eggsplore_pay/Eggsplore_Pay_Card.dart';
import 'package:eggsplore/pages/eggsplore_pay_page.dart';
import 'package:eggsplore/pages/chat_page.dart';
import 'package:eggsplore/bar/bottom_nav.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/model/product.dart';
import 'package:eggsplore/service/product_service.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:eggsplore/pages/search_page.dart';
import 'package:eggsplore/widget/bannerSlider.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/app_routes.dart';

// Provider untuk mengambil data user
final userProvider = FutureProvider<User>((ref) async {
  return UserService.getCurrentUser();
});

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const int _pageSize = 20;
  static const List<(String, String)> _sortOptions = [
    ('newest', 'Terbaru'),
    ('rating', 'Rating tertinggi'),
    ('price_asc', 'Harga terendah'),
    ('price_desc', 'Harga tertinggi'),
  ];

  final ScrollController _scrollController = ScrollController();
  final PageController _shortcutController = PageController();
  double _scrollOffset = 0.0;
  int _shortcutPage = 0;

  // State feed produk (infinite scroll)
  final List<Product> _products = [];
  int _page = 0;
  bool _hasMore = true;
  bool _isLoading = false;
  Object? _error;
  String _sort = 'newest';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!mounted) return;
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
      // Muat halaman berikutnya saat mendekati dasar daftar.
      if (_scrollController.position.extentAfter < 400) {
        _loadMore();
      }
    });
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    final requestedSort = _sort;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await ProductService.fetchProductsPage(
        page: _page + 1,
        perPage: _pageSize,
        sort: requestedSort,
      );
      if (!mounted || requestedSort != _sort)
        return; // urutan diganti saat loading
      setState(() {
        _products.addAll(result.products);
        _page = result.currentPage;
        _hasMore = result.hasMore;
      });
    } catch (e) {
      if (!mounted || requestedSort != _sort) return;
      setState(() => _error = e);
    } finally {
      if (mounted && requestedSort == _sort) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(userProvider);
    setState(() {
      _products.clear();
      _page = 0;
      _hasMore = true;
      _error = null;
      _isLoading = false;
    });
    await _loadMore();
  }

  void _changeSort(String sort) {
    if (sort == _sort) return;
    setState(() {
      _sort = sort;
      _products.clear();
      _page = 0;
      _hasMore = true;
      _error = null;
      _isLoading = false;
    });
    _loadMore();
  }

  Widget _buildProductFeed(Appsized size) {
    return Padding(
      padding: EdgeInsets.fromLTRB(size.md, size.sm, size.md, size.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rekomendasi untukmu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          // Chip urutan ala marketplace
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _sortOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final (value, label) = _sortOptions[i];
                final selected = value == _sort;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) => _changeSort(value),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.ink : AppColors.muted,
                  ),
                  selectedColor: AppColors.primary.withValues(alpha: 0.25),
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  visualDensity: VisualDensity.compact,
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_products.isEmpty && _isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_products.isEmpty && _error != null)
            _buildFeedError()
          else if (_products.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text(AppStrings.noproductyet)),
            )
          else ...[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: size.sm,
                mainAxisSpacing: size.sm,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, index) {
                final product = _products[index];
                return ProductCard(
                  key: ValueKey(product.id),
                  productId: product.id,
                  name: product.name,
                  price: product.price,
                  image: product.image,
                  rating: product.averageRating,
                  ratingCount: product.ratingCount,
                  shopName: product.shopName,
                );
              },
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _buildFeedError()
            else if (!_hasMore)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Kamu sudah melihat semua produk',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(
            '${AppStrings.failproductload} $_error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _loadMore, child: const Text('Coba lagi')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _shortcutController.dispose();
    super.dispose();
  }

  void _navigateToEggsplorePay() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EggsplorePayPage()),
    );

    if (mounted) {
      ref.invalidate(userProvider);
    }
  }

  void _showCategories() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih kategori',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                    'Makanan',
                    'Elektronik',
                    'Fashion',
                    'Rumah tangga',
                    'Kecantikan',
                    'Hobi',
                  ].map((category) {
                    return ActionChip(
                      label: Text(category),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SearchPage(query: category),
                          ),
                        );
                      },
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu shortcut: 2 halaman x 4 item, ukurannya pas lebar kartu
  /// (tidak ada item yang kepotong) dengan titik indikator di bawahnya.
  Widget _buildShortcuts() {
    final shortcuts = <_ShortcutData>[
      _ShortcutData(Icons.category_outlined, 'Kategori', _showCategories),
      _ShortcutData(
        Icons.local_offer_outlined,
        'Promo',
        () => Navigator.pushNamed(context, AppRoutes.notifications),
      ),
      _ShortcutData(
        Icons.storefront_outlined,
        'Toko Pilihan',
        () => Navigator.pushNamed(context, AppRoutes.shopresult),
      ),
      _ShortcutData(
        Icons.flash_on_outlined,
        'Flash Sale',
        () => Navigator.pushNamed(context, AppRoutes.trending),
      ),
      _ShortcutData(
        Icons.local_shipping_outlined,
        'Gratis Ongkir',
        () => Navigator.pushNamed(context, AppRoutes.notifications),
      ),
      _ShortcutData(
        Icons.confirmation_number_outlined,
        'Voucher',
        () => Navigator.pushNamed(context, AppRoutes.notifications),
      ),
      _ShortcutData(
        Icons.favorite_border,
        'Wishlist',
        () => Navigator.pushNamed(context, AppRoutes.profile),
      ),
      _ShortcutData(
        Icons.receipt_long_outlined,
        'Pesanan',
        () => Navigator.pushNamed(context, AppRoutes.transaction),
      ),
    ];
    const perPage = 4;
    final pageCount = (shortcuts.length / perPage).ceil();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 70,
            child: PageView.builder(
              controller: _shortcutController,
              itemCount: pageCount,
              onPageChanged: (i) => setState(() => _shortcutPage = i),
              itemBuilder: (context, page) {
                final items = shortcuts.skip(page * perPage).take(perPage);
                return Row(
                  children: [
                    for (final item in items)
                      Expanded(
                        child: _HomeShortcut(
                          icon: item.icon,
                          label: item.label,
                          onTap: item.onTap,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          _ShortcutIndicator(active: _shortcutPage, count: pageCount),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = Appsized(context);
    // Header gradien: status bar + search bar + separuh atas banner.
    final bgHeight = MediaQuery.of(context).padding.top + 200;
    final userAsyncValue = ref.watch(userProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: Stack(
          children: [
            Positioned(
              top: -_scrollOffset.clamp(0.0, bgHeight).toDouble(),
              left: 0,
              right: 0,
              height: bgHeight,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary,
                      Color(0xFFFFCB57),
                      AppColors.canvas,
                    ],
                    stops: [0.0, 0.62, 1.0],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.md,
                      vertical: size.sm,
                    ),
                    child: TopNavBar(
                      onChatTap: () {
                        // Logika navigasi ke halaman Chat
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ChatPage(),
                          ),
                        );
                      },
                      onSearch: (value) {
                        // Logika navigasi ke halaman Search
                        final query = value.trim();
                        if (query.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SearchPage(query: query),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        controller: _scrollController,
                        padding: EdgeInsets.zero,
                        children: [
                          const BannerSlider(
                            images: [
                              AppImages.homeBanner,
                              AppImages.homeBanner,
                              AppImages.homeBanner,
                            ],
                          ),
                          _buildShortcuts(),
                          userAsyncValue.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (err, stack) => Center(
                              child: Text('${AppStrings.failloaduser} $err'),
                            ),
                            data: (user) => EggsplorePayCard(
                              balance: user.balance,
                              onTap: _navigateToEggsplorePay,
                            ),
                          ),
                          _buildProductFeed(size),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
      ),
    );
  }
}

class _HomeShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HomeShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.ink,
          ),
        ),
      ],
    ),
  );
}

class _ShortcutData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShortcutData(this.icon, this.label, this.onTap);
}

class _ShortcutIndicator extends StatelessWidget {
  final int active;
  final int count;

  const _ShortcutIndicator({required this.active, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: index == active ? 22 : 8,
          height: 5,
          decoration: BoxDecoration(
            color: index == active ? AppColors.primary : AppColors.border,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
