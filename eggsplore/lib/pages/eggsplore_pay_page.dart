import 'package:eggsplore/constants/text_string.dart';
import 'package:eggsplore/model/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:eggsplore/constants/colors.dart';
import 'package:eggsplore/widget/topup_item.dart';
import 'package:eggsplore/service/user_service.dart';
import 'package:eggsplore/widget/formatter.dart';

class EggsplorePayPage extends StatefulWidget {
  const EggsplorePayPage({super.key});

  @override
  State<EggsplorePayPage> createState() => _EggsplorePayPageState();
}

class _EggsplorePayPageState extends State<EggsplorePayPage> {
  static const _presets = <double>[10000, 30000, 50000, 70000, 100000, 200000];
  static const _minTopUp = 10000.0;

  User? _currentUser;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _hideBalance = false;
  double? _selected;
  final TextEditingController _customController = TextEditingController();

  /// Nominal yang akan di-top up: isian manual lebih diutamakan dari chip.
  double get _amount {
    final custom = double.tryParse(_customController.text);
    return custom ?? _selected ?? 0;
  }

  bool get _canSubmit => _amount >= _minTopUp && !_isSubmitting;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    try {
      final user = await UserService.getCurrentUser();
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppStrings.faildataload} ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _submitTopUp() async {
    if (!_canSubmit) return;
    final amount = _amount;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final newBalance = await UserService.topUp(amount);
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    final messenger = ScaffoldMessenger.of(context);

    if (newBalance != null) {
      setState(() {
        _currentUser = _currentUser?.copyWith(balance: newBalance);
        _selected = null;
        _customController.clear();
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text('${AppStrings.successtopup} ${formatRupiah(amount)}'),
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.failtopup)),
      );
    }
  }

  void _popWithBalance() =>
      Navigator.pop(context, _currentUser?.balance ?? 0.0);

  void _showSoon(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  // ---------------------------------------------------------------- widgets

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.canvas,
      surfaceTintColor: AppColors.canvas,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
        onPressed: _popWithBalance,
      ),
      title: const Text(
        'Eggsplore Pay',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    final user = _currentUser!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF2E2F33), Color(0xFF16171A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Cahaya amber dekoratif di pojok kanan atas.
          Positioned(
            top: -70,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.55),
                    AppColors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.18),
                    AppColors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 18,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'EggsplorePay',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _showSoon('Riwayat transaksi segera hadir'),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Riwayat',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Text(
                      'Saldo tersedia',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() => _hideBalance = !_hideBalance),
                      child: Icon(
                        _hideBalance
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _hideBalance ? 'Rp ••••••' : formatRupiah(user.balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  user.name,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBonusBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              size: 16,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              AppStrings.getbonustopup,
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, [String? subtitle]) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: AppColors.ink,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPresetGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.2,
        children: _presets.map((amount) {
          return TopUpItem(
            amount: amount,
            selected: _customController.text.isEmpty && _selected == amount,
            onTap: (value) {
              FocusScope.of(context).unfocus();
              setState(() {
                _selected = value;
                _customController.clear();
              });
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCustomField() {
    final custom = double.tryParse(_customController.text);
    final tooLow = custom != null && custom < _minTopUp;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: tooLow ? AppColors.danger : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _customController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                    onChanged: (_) => setState(() {
                      if (_customController.text.isNotEmpty) _selected = null;
                    }),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Nominal lainnya',
                      hintStyle: TextStyle(
                        fontWeight: FontWeight.w400,
                        color: AppColors.muted,
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              'Minimal top up ${formatRupiah(_minTopUp)}',
              style: TextStyle(
                fontSize: 12,
                color: tooLow ? AppColors.danger : AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total top up',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(_amount),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _canSubmit ? _submitTopUp : null,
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
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.ink,
                          ),
                        )
                      : const Text(
                          'Top Up',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _popWithBalance();
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: _buildAppBar(),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _currentUser == null
            ? const Center(child: Text(AppStrings.faildatauserload))
            : GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    _buildBalanceCard(),
                    _buildBonusBanner(),
                    const SizedBox(height: 24),
                    _sectionTitle(
                      'Pilih nominal',
                      'Saldo langsung masuk setelah top up',
                    ),
                    _buildPresetGrid(),
                    const SizedBox(height: 14),
                    _buildCustomField(),
                  ],
                ),
              ),
        bottomNavigationBar: _isLoading || _currentUser == null
            ? null
            : _buildBottomBar(),
      ),
    );
  }
}
