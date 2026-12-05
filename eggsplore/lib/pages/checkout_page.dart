import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/model/cart_item.dart';
import 'package:eggsplore/model/order.dart';
import 'package:eggsplore/model/user.dart';
import 'package:eggsplore/pages/eggsplore_pay_page.dart';
import 'package:eggsplore/pages/modify_profile_info_page.dart';
import 'package:eggsplore/pages/provider/auth_provider.dart';
import 'package:eggsplore/pages/provider/cart_provider.dart';
import 'package:eggsplore/pages/provider/checkout_provider.dart';
import 'package:eggsplore/service/checkout_service.dart';
import 'package:eggsplore/widget/formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _PayMethod {
  eggsplorePay('EggsplorePay'),
  cod('COD');

  final String apiValue;
  const _PayMethod(this.apiValue);
}

class CheckoutPage extends ConsumerStatefulWidget {
  final List<CartItem> itemsToCheckout;

  const CheckoutPage({super.key, required this.itemsToCheckout});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  static const double _shippingFee = 10000;

  _PayMethod _method = _PayMethod.eggsplorePay;

  double get _itemsSubtotal => widget.itemsToCheckout.fold<double>(
    0,
    (sum, item) => sum + item.price * item.quantity,
  );

  // Sama dengan perhitungan di backend (CheckoutController).
  int get _serviceFee {
    final fee = _itemsSubtotal * 0.025;
    return (fee < 2000 ? 2000 : fee).toInt();
  }

  double get _total => _itemsSubtotal + _shippingFee + _serviceFee;

  bool _hasText(String? s) => s != null && s.trim().isNotEmpty;

  Future<void> _editAddress(User user) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModifyProfileInfoPage(currentUser: user),
      ),
    );
    if (mounted) ref.invalidate(authProvider);
  }

  Future<void> _openTopUp() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EggsplorePayPage()),
    );
    if (mounted) ref.invalidate(authProvider);
  }

  void _submit(User user) {
    final params = CheckoutParams(
      shippingAddress: user.address!.trim(),
      receiverName: user.name,
      receiverPhone: _hasText(user.phoneNumber)
          ? user.phoneNumber!.trim()
          : '-',
      paymentMethod: _method.apiValue,
      items: widget.itemsToCheckout
          .map(
            (item) => CartItemToSend(
              productId: item.productId,
              quantity: item.quantity,
            ),
          )
          .toList(),
    );
    // Error ditampilkan lewat listener di build(), jadi aman diabaikan di sini.
    ref.read(checkoutProvider.notifier).checkout(params).catchError((_) {});
  }

  void _listenCheckout() {
    ref.listen<AsyncValue<Order?>>(checkoutProvider, (previous, current) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.removeCurrentSnackBar();

      if (current.isLoading) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Memproses pesanan...')),
        );
      } else if (current.hasError) {
        final message = current.error.toString().replaceFirst(
          'Exception: ',
          '',
        );
        messenger.showSnackBar(
          SnackBar(
            content: Text('Checkout gagal: $message'),
            backgroundColor: AppColors.danger,
          ),
        );
      } else if (current.hasValue && current.value != null) {
        final order = current.value!;
        final isCod = order.paymentMethod == 'COD';
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              isCod
                  ? 'Pesanan dibuat! Siapkan ${formatRupiah(order.totalAmount)} tunai saat pesanan tiba.'
                  : 'Pembayaran berhasil',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        ref.invalidate(authProvider);
        ref.invalidate(cartProvider);
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(AppRoutes.homepage, (route) => false);
          }
        });
      }
    });
  }

  // ---------------------------------------------------------------- sections

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildAddressCard(User? user) {
    if (user == null) {
      return _card(
        child: const Text(
          'Harap login untuk melanjutkan checkout.',
          style: TextStyle(
            color: AppColors.danger,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final hasAddress = _hasText(user.address);
    final hasPhone = _hasText(user.phoneNumber);

    return _card(
      child: InkWell(
        onTap: () => _editAddress(user),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _sectionHeader(
                    Icons.location_on_rounded,
                    'Alamat Pengiriman',
                  ),
                ),
                Text(
                  hasAddress ? 'Ubah' : 'Atur',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.price,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              hasPhone ? '${user.name}  |  ${user.phoneNumber}' : user.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 3),
            if (hasAddress)
              Text(
                user.address!.trim(),
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: AppColors.muted,
                ),
              )
            else
              Row(
                children: const [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: AppColors.danger,
                  ),
                  SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Alamat belum diatur. Atur dulu untuk membuat pesanan.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductRow(CartItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 60,
              height: 60,
              color: AppColors.canvas,
              child: item.image != null && item.image!.isNotEmpty
                  ? Image.network(
                      item.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.muted,
                      ),
                    )
                  : const Icon(Icons.image_outlined, color: AppColors.muted),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      formatRupiah(item.price),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.price,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'x${item.quantity}',
                      style: const TextStyle(
                        fontSize: 13,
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
    );
  }

  Widget _buildProductsCard() {
    final byShop = <String, List<CartItem>>{};
    for (final item in widget.itemsToCheckout) {
      byShop.putIfAbsent(item.shopName, () => []).add(item);
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.shopping_bag_rounded, 'Produk Dipesan'),
          const SizedBox(height: 8),
          for (final entry in byShop.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      entry.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final item in entry.value) _buildProductRow(item),
          ],
          const Divider(height: 18, color: AppColors.border),
          Row(
            children: const [
              Icon(
                Icons.local_shipping_outlined,
                size: 16,
                color: AppColors.success,
              ),
              SizedBox(width: 6),
              Text(
                'Reguler  |  estimasi tiba < 2 hari',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _methodTile({
    required _PayMethod method,
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? extra,
  }) {
    final selected = _method == method;
    return GestureDetector(
      onTap: () => setState(() => _method = method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.10)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.canvas,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                  if (extra != null) extra,
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(User? user) {
    final balance = user?.balance ?? 0;
    final enough = balance >= _total;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.payments_rounded, 'Metode Pembayaran'),
          _methodTile(
            method: _PayMethod.eggsplorePay,
            icon: Icons.account_balance_wallet_rounded,
            title: 'EggsplorePay',
            subtitle: 'Saldo ${formatRupiah(balance)}',
            extra: user != null && !enough
                ? Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        const Text(
                          'Saldo tidak cukup.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _openTopUp,
                          child: const Text(
                            'Top Up',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.price,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          _methodTile(
            method: _PayMethod.cod,
            icon: Icons.local_atm_rounded,
            title: 'Bayar di Tempat (COD)',
            subtitle: 'Bayar tunai ke kurir saat pesanan tiba',
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
      color: bold ? AppColors.ink : AppColors.muted,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
            value,
            style: bold
                ? style.copyWith(color: AppColors.price)
                : style.copyWith(color: AppColors.ink),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.receipt_long_rounded, 'Rincian Pembayaran'),
          const SizedBox(height: 8),
          _summaryRow('Subtotal Pesanan', formatRupiah(_itemsSubtotal)),
          _summaryRow('Ongkos Kirim', formatRupiah(_shippingFee)),
          _summaryRow('Biaya Layanan', formatRupiah(_serviceFee.toDouble())),
          const Divider(height: 16, color: AppColors.border),
          _summaryRow('Total Pembayaran', formatRupiah(_total), bold: true),
          if (_method == _PayMethod.cod)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Bayar tunai sejumlah total di atas kepada kurir saat pesanan tiba.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(User? user, bool isLoading) {
    final isCod = _method == _PayMethod.cod;
    final hasAddress = user != null && _hasText(user.address);
    final balanceOk = isCod || (user?.balance ?? 0) >= _total;
    final canSubmit = user != null && hasAddress && balanceOk && !isLoading;

    String? hint;
    if (user != null && !hasAddress) {
      hint = 'Atur alamat pengiriman dulu';
    } else if (user != null && !balanceOk) {
      hint = 'Saldo tidak cukup, pilih COD atau Top Up';
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      hint,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        Text(
                          formatRupiah(_total),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.price,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: canSubmit ? () => _submit(user) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.ink,
                        disabledBackgroundColor: AppColors.primary.withValues(
                          alpha: 0.3,
                        ),
                        disabledForegroundColor: AppColors.ink.withValues(
                          alpha: 0.45,
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.ink,
                              ),
                            )
                          : Text(
                              isCod ? 'Buat Pesanan' : 'Bayar Sekarang',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _listenCheckout();

    final checkoutState = ref.watch(checkoutProvider);
    final user = ref.watch(authProvider).value;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 16),
        children: [
          _buildAddressCard(user),
          _buildProductsCard(),
          _buildPaymentCard(user),
          _buildSummaryCard(),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(user, checkoutState.isLoading),
    );
  }
}
