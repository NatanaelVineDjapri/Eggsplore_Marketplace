import 'package:eggsplore/constants/api_config.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/constants/images.dart';
import 'package:eggsplore/model/user.dart';
import 'package:flutter/material.dart';

/// Kepala halaman profil: latar amber bermotif buah, avatar + nama di kiri,
/// ikon pengaturan / keranjang / chat di kanan, dan strip info pesanan aktif.
class ProfileHeader extends StatelessWidget {
  final User? user;
  final bool loading;
  final int cartCount;
  final int activeOrders;
  final VoidCallback onSettings;
  final VoidCallback onCart;
  final VoidCallback onChat;
  final VoidCallback onActiveOrders;

  const ProfileHeader({
    super.key,
    required this.user,
    required this.loading,
    required this.cartCount,
    required this.activeOrders,
    required this.onSettings,
    required this.onCart,
    required this.onChat,
    required this.onActiveOrders,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = user?.image ?? '';
    final String? imageUrl = imagePath.isEmpty
        ? null
        : (imagePath.startsWith('http')
              ? imagePath
              : "${ApiConfig.serverUrl}$imagePath");

    return Container(
      width: double.infinity,
      color: AppColors.primary,
      child: Stack(
        children: [
          // Motif buah (PNG transparan) di atas warna amber
          Positioned.fill(
            child: Image.asset(
              AppImages.shopPattern,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 10,
              8,
              14,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Container(
                          width: 52,
                          height: 52,
                          color: AppColors.canvas,
                          child: imageUrl == null
                              ? const _AvatarFallback()
                              : Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const _AvatarFallback(),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loading ? 'Memuat...' : (user?.name ?? 'Tamu'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            user?.email ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.ink.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _HeaderIcon(Icons.settings_outlined, onSettings),
                    _HeaderIcon(
                      Icons.shopping_cart_outlined,
                      onCart,
                      badge: cartCount,
                    ),
                    _HeaderIcon(Icons.chat_bubble_outline_rounded, onChat),
                  ],
                ),
                if (activeOrders > 0) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: onActiveOrders,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_shipping_outlined,
                                size: 18,
                                color: AppColors.ink,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Kamu punya $activeOrders pesanan yang sedang berjalan',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: AppColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badge;
  const _HeaderIcon(this.icon, this.onTap, {this.badge = 0});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 24, color: AppColors.ink),
            if (badge > 0)
              Positioned(
                top: -5,
                right: -7,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback();

  @override
  Widget build(BuildContext context) => const Icon(
    Icons.person_rounded,
    size: 30,
    color: AppColors.muted,
  );
}
