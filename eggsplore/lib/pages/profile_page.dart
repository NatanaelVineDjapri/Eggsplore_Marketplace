import 'package:eggsplore/bar/bottom_nav.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/model/user.dart';
import 'package:eggsplore/pages/provider/like_provider.dart';
import 'package:eggsplore/service/user_service.dart';
import 'package:eggsplore/widget/product.dart';
import 'package:eggsplore/widget/profile/profile_actions_card.dart';
import 'package:eggsplore/widget/profile/profile_info_card.dart';
import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/pages/eggsplore_pay_page.dart';
import 'package:eggsplore/pages/modify_profile_info_page.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';
import 'package:eggsplore/widget/eggsplore_pay/Eggsplore_Pay_Card.dart';
import 'package:eggsplore/pages/provider/order_provider.dart';
import 'package:eggsplore/widget/recommendation_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eggsplore/constants/colors.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late Future<User?> userFuture;

  @override
  void initState() {
    super.initState();
    userFuture = UserService.getCurrentUser();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(cartProvider.notifier).loadCart();
    });
  }

  Future<void> _reload() async {
    ref.invalidate(orderSummaryProvider);
    ref.invalidate(likedProductsProvider);
    final f = UserService.getCurrentUser();
    setState(() {
      userFuture = f;
    });
    await f;
  }

  Future<void> _editProfile(User? user) async {
    if (user == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModifyProfileInfoPage(currentUser: user),
      ),
    );
    if (!mounted) return;
    final fresh = UserService.getCurrentUser();
    setState(() {
      userFuture = fresh;
    });
  }

  Future<void> _topUp() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EggsplorePayPage()),
    );
    if (!mounted) return;
    final fresh = UserService.getCurrentUser();
    setState(() {
      userFuture = fresh;
    });
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final likedProductsAsync = ref.watch(likedProductsProvider);
    final summary = ref.watch(orderSummaryProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: RefreshIndicator(
        color: AppColors.primary,
        edgeOffset: 80,
        onRefresh: _reload,
        child: FutureBuilder<User?>(
          future: userFuture,
          builder: (context, snap) {
            final user = snap.data;
            return ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ProfileHeader(
                  user: user,
                  loading: snap.connectionState == ConnectionState.waiting,
                  cartCount: ref.watch(cartProvider).length,
                  activeOrders:
                      (summary?.process ?? 0) + (summary?.sent ?? 0),
                  onSettings: () => _editProfile(user),
                  onCart: () => Navigator.pushNamed(context, AppRoutes.cart),
                  onChat: () => Navigator.pushNamed(context, AppRoutes.chat),
                  onActiveOrders: () =>
                      Navigator.pushNamed(context, AppRoutes.onProcess),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ProfileActionsCard(),
                      const SizedBox(height: 10),
                      _ListCard(
                        children: [
                          _ListRow(
                            icon: Icons.storefront_outlined,
                            title: 'Toko Saya',
                            trailing: 'Kelola produk & pesanan',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.myshop,
                            ),
                          ),
                          _ListRow(
                            icon: Icons.receipt_long_outlined,
                            title: 'Riwayat Transaksi',
                            trailing: '${summary?.all ?? 0} pesanan',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.transaction,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      EggsplorePayCard(
                        balance: user?.balance ?? 0,
                        onTap: _topUp,
                        margin: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 18),
                      _sectionTitle('Wishlist'),
                      likedProductsAsync.when(
                        data: (likedProducts) {
                          if (likedProducts.isEmpty) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 22),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.favorite_border_rounded,
                                    color: AppColors.muted,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    AppStrings.noproductwishlist,
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            final notifier = ref.read(
                              likeStateProvider.notifier,
                            );
                            notifier.seedLiked(likedProducts.map((p) => p.id));
                          });

                          return GridView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: likedProducts.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 0.64,
                                ),
                            itemBuilder: (context, index) {
                              final product = likedProducts[index];
                              final isLiked =
                                  ref
                                      .watch(likeStateProvider)[product.id]
                                      ?.userLiked ??
                                  false;
                              return ProductCard(
                                productId: product.id,
                                name: product.name,
                                price: product.price,
                                image: product.image,
                                isLiked: isLiked,
                              );
                            },
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        error: (err, stack) =>
                            Text('${AppStrings.usererror} $err'),
                      ),
                      const SizedBox(height: 22),
                      const RecommendationSection(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}

class _ListCard extends StatelessWidget {
  final List<Widget> children;
  const _ListCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 48, color: AppColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String trailing;
  final VoidCallback onTap;

  const _ListRow({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 21, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            Text(
              trailing,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
