import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/bar/bottom_nav.dart';
import 'package:eggsplore/constants/colors.dart';

enum _NotifType {
  order('Pesanan'),
  promo('Promo'),
  info('Info');

  final String label;
  const _NotifType(this.label);
}

class _Notif {
  final _NotifType type;
  final String title;
  final String body;
  final String time;
  final String group;
  final String? tileLabel; // teks besar di tile promo, mis. '30%'
  final String? code;
  final String? validUntil;
  final List<String> terms;
  final IconData icon;
  bool unread;

  _Notif({
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    required this.group,
    required this.icon,
    this.tileLabel,
    this.code,
    this.validUntil,
    this.terms = const [],
    this.unread = false,
  });
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // Belum ada endpoint notifikasi di backend, jadi isinya data contoh.
  final List<_Notif> _items = [
    _Notif(
      type: _NotifType.order,
      title: 'Pesanan sedang dikemas',
      body:
          'Penjual sedang menyiapkan pesananmu. Kami kabari lagi saat dikirim.',
      time: '5 mnt lalu',
      group: 'Hari ini',
      icon: Icons.inventory_2_rounded,
      unread: true,
    ),
    _Notif(
      type: _NotifType.info,
      title: 'Top up berhasil',
      body: 'Saldo EggsplorePay kamu bertambah Rp50.000.',
      time: '1 jam lalu',
      group: 'Hari ini',
      icon: Icons.account_balance_wallet_rounded,
      unread: true,
    ),
    _Notif(
      type: _NotifType.promo,
      title: 'Voucher pengguna baru',
      body:
          'Diskon hingga 30% untuk pembelian pertamamu. Pakai sebelum akhir pekan!',
      time: '3 jam lalu',
      group: 'Hari ini',
      icon: Icons.local_offer_rounded,
      tileLabel: '30%',
      code: 'EGGBARU30',
      validUntil: 'Berlaku sampai 31 Desember 2026',
      terms: const [
        'Khusus pengguna yang belum pernah bertransaksi.',
        'Diskon 30% hingga maksimal Rp30.000.',
        'Minimum belanja Rp50.000.',
        'Tidak dapat digabung dengan voucher lain.',
      ],
      unread: true,
    ),
    _Notif(
      type: _NotifType.order,
      title: 'Pesanan dalam perjalanan',
      body: 'Kurir sedang mengantar pesananmu. Estimasi tiba hari ini.',
      time: 'Kemarin, 16.20',
      group: 'Kemarin',
      icon: Icons.local_shipping_rounded,
    ),
    _Notif(
      type: _NotifType.promo,
      title: 'Gratis ongkir hari ini',
      body: 'Nikmati gratis ongkir tanpa minimum belanja khusus hari ini.',
      time: 'Kemarin, 09.00',
      group: 'Kemarin',
      icon: Icons.local_offer_rounded,
      tileLabel: 'FREE',
      code: 'ONGKIRHEMAT',
      validUntil: 'Berlaku sampai hari ini, 23.59',
      terms: const [
        'Gratis ongkir hingga Rp10.000 tanpa minimum belanja.',
        'Berlaku untuk pengiriman reguler.',
        'Satu kali pakai per akun.',
      ],
    ),
    _Notif(
      type: _NotifType.order,
      title: 'Pesanan selesai',
      body: 'Pesananmu sudah diterima. Beri ulasan untuk bantu pembeli lain.',
      time: '3 hari lalu',
      group: 'Minggu ini',
      icon: Icons.check_circle_rounded,
    ),
    _Notif(
      type: _NotifType.promo,
      title: 'Diskon spesial Eggsplore',
      body: 'Kumpulkan voucher dan hemat lebih banyak di toko pilihan.',
      time: '4 hari lalu',
      group: 'Minggu ini',
      icon: Icons.local_offer_rounded,
      tileLabel: '25RB',
      code: 'EGGSPESIAL25',
      validUntil: 'Berlaku sampai 20 Desember 2026',
      terms: const [
        'Potongan Rp25.000 untuk belanja di toko pilihan.',
        'Minimum belanja Rp150.000.',
        'Kuota terbatas, siapa cepat dia dapat.',
      ],
    ),
    _Notif(
      type: _NotifType.info,
      title: 'Login dari perangkat baru',
      body: 'Kami mendeteksi login ke akunmu dari perangkat Android.',
      time: '5 hari lalu',
      group: 'Minggu ini',
      icon: Icons.shield_rounded,
    ),
  ];

  _NotifType? _filter; // null = semua

  int get _unreadCount => _items.where((n) => n.unread).length;

  List<_Notif> get _visible => _filter == null
      ? _items
      : _items.where((n) => n.type == _filter).toList();

  int _unreadOf(_NotifType? type) =>
      _items.where((n) => n.unread && (type == null || n.type == type)).length;

  void _markAllRead() {
    setState(() {
      for (final n in _items) {
        n.unread = false;
      }
    });
  }

  // ---------------------------------------------------------------- widgets

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      title: const Text(
        'Notifikasi',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _unreadCount == 0 ? null : _markAllRead,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.price,
            disabledForegroundColor: AppColors.muted,
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: const Text(
            'Tandai dibaca',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, _NotifType? type) {
    final selected = _filter == type;
    final unread = _unreadOf(type);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _filter = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
              if (unread > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip('Semua', null),
            for (final t in _NotifType.values) _chip(t.label, t),
          ],
        ),
      ),
    );
  }

  Color _typeColor(_NotifType type) {
    switch (type) {
      case _NotifType.order:
        return AppColors.primary;
      case _NotifType.promo:
        return AppColors.price;
      case _NotifType.info:
        return AppColors.ink;
    }
  }

  Widget _leading(_Notif n) {
    if (n.type == _NotifType.promo) {
      return Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [AppColors.price, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(n.icon, size: 20, color: Colors.white),
            if (n.tileLabel != null)
              Text(
                n.tileLabel!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
          ],
        ),
      );
    }
    final color = _typeColor(n.type);
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(n.icon, color: color, size: 26),
    );
  }

  Widget _buildTile(_Notif n) {
    return Dismissible(
      key: ObjectKey(n),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.only(right: 22),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => setState(() => _items.remove(n)),
      child: GestureDetector(
        onTap: () {
          setState(() => n.unread = false);
          if (n.type == _NotifType.promo) _showPromoDetail(n);
        },
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: n.unread
                ? AppColors.primary.withValues(alpha: 0.07)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: n.unread
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _leading(n),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: n.unread
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        if (n.unread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      n.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          n.type.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: n.type == _NotifType.order
                                ? AppColors.price
                                : _typeColor(n.type),
                          ),
                        ),
                        const Text(
                          '  •  ',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          n.time,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupHeader(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.muted,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  void _showPromoDetail(_Notif n) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [AppColors.price, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(n.icon, size: 34, color: Colors.white),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (n.validUntil != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              n.validUntil!,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                n.body,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  color: AppColors.ink,
                ),
              ),
              if (n.code != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Kode',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          n.code!,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: n.code!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kode disalin')),
                          );
                        },
                        child: const Text(
                          'Salin',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.price,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (n.terms.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Syarat & Ketentuan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                for (final t in n.terms)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '•  ',
                          style: TextStyle(color: AppColors.muted),
                        ),
                        Expanded(
                          child: Text(
                            t,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.homepage,
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.ink,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Belanja Sekarang',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 46,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum ada notifikasi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Info pesanan, promo, dan kabar terbaru akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    final visible = _visible;
    if (visible.isEmpty) return _buildEmpty();

    final children = <Widget>[];
    String? lastGroup;
    for (final n in visible) {
      if (n.group != lastGroup) {
        children.add(_groupHeader(n.group));
        lastGroup = n.group;
      }
      children.add(_buildTile(n));
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilters(),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Expanded(child: _buildList()),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }
}
