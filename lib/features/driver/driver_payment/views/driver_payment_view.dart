import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../injection_container.dart';
import '../../data/driver_models.dart';
import '../../data/driver_repo.dart';
import 'paymob_webview_screen.dart';

class DriverPaymentView extends StatefulWidget {
  const DriverPaymentView({super.key});

  @override
  State<DriverPaymentView> createState() => _DriverPaymentViewState();
}

class _DriverPaymentViewState extends State<DriverPaymentView> {
  final _walletCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _swiftCtrl = TextEditingController();
  final _ibanCtrl = TextEditingController();
  final _rechargeAmountCtrl = TextEditingController();

  bool _loading = true;
  bool _savingWallet = false;
  bool _savingBank = false;
  bool _savingPreferred = false;
  double _balance = 0;
  String _currency = 'EGP';
  bool _hasWallet = false;
  bool _hasBank = false;
  String? _preferred; // 'wallet' | 'bank' | null
  double _platformBalance = 0;
  bool _isBlocked = false;

  bool _recharging = false;
  bool _confirmingPayment = false;
  String _rechargeMethod = 'wallet'; // 'wallet' | 'card' — Paymob's Unified
  // Checkout page lets the driver pick either regardless; this is only
  // recorded on the Transaction for bookkeeping.

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final repo = sl<DriverRepo>();
    final dio = sl<DioClient>();
    try {
      final results = await Future.wait([
        repo.getBalance(),
        dio.dio.get(ApiEndpoints.driverProfile),
      ]);
      final bal = results[0] as dynamic;
      final profileRes = results[1] as dynamic;
      if (!mounted) return;

      // Extract payout method from profile response
      Map<String, dynamic> extract(dynamic d) =>
          d is Map ? Map<String, dynamic>.from(d) : <String, dynamic>{};

      final profileData = extract(profileRes.data);
      final data = extract(profileData['data']);
      final driver = extract(data['driver']);
      final payout = extract(driver['payoutMethod']);

      // Wallet and bank are independent sub-objects now — both can be
      // populated at once, independent of which one is "preferred".
      final wallet = extract(payout['wallet']);
      final walletNumber = wallet['walletNumber'];
      if (walletNumber is String && walletNumber.isNotEmpty) {
        _walletCtrl.text = walletNumber;
      }

      final bank = extract(payout['bank']);
      final holder = bank['accountHolderName'];
      if (holder is String) _holderCtrl.text = holder;
      final bankName = bank['bankName'];
      if (bankName is String) _bankNameCtrl.text = bankName;
      final swift = bank['swiftCode'];
      if (swift is String) _swiftCtrl.text = swift;
      final iban = bank['iban'];
      if (iban is String) _ibanCtrl.text = iban;

      setState(() {
        _balance = bal.pendingBalance;
        _currency = bal.currency.isNotEmpty ? bal.currency : 'EGP';
        _hasWallet = _walletCtrl.text.isNotEmpty;
        _hasBank = _holderCtrl.text.isNotEmpty && _ibanCtrl.text.isNotEmpty;
        _preferred = payout['preferred'] is String
            ? payout['preferred'] as String
            : null;
        _platformBalance = bal.platformBalance;
        _isBlocked = bal.isBlocked;
        _loading = false;
      });
    } on ApiError {
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveWallet() async {
    final text = _walletCtrl.text.trim();
    if (text.isEmpty) {
      _snack('Enter a wallet number');
      return;
    }
    final ok = await _confirm('Save wallet number "$text"?');
    if (!ok) return;

    setState(() => _savingWallet = true);
    try {
      await sl<DriverRepo>().saveWallet({'walletNumber': text});
      _snack('Wallet saved', success: true);
      if (mounted) {
        setState(() {
          _hasWallet = true;
          _preferred ??= 'wallet'; // backend defaults it the same way
        });
      }
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _savingWallet = false);
    }
  }

  Future<void> _saveBank() async {
    final holder = _holderCtrl.text.trim();
    final iban = _ibanCtrl.text.trim();
    if (holder.isEmpty || iban.isEmpty) {
      _snack('Name and IBAN are required');
      return;
    }
    final ok = await _confirm('Save bank details for $holder?');
    if (!ok) return;

    setState(() => _savingBank = true);
    try {
      await sl<DriverRepo>().saveBank({
        'holderName': holder,
        'bankName': _bankNameCtrl.text.trim(),
        'swiftCode': _swiftCtrl.text.trim(),
        'iban': iban,
      });
      _snack('Bank details saved', success: true);
      if (mounted) {
        setState(() {
          _hasBank = true;
          _preferred ??= 'bank'; // backend defaults it the same way
        });
      }
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _savingBank = false);
    }
  }

  Future<void> _recharge(double amount) async {
    if (_recharging || amount <= 0) return;
    setState(() => _recharging = true);
    try {
      final result = await sl<DriverRepo>().rechargeBalance(
        amount: amount,
        method: _rechargeMethod,
      );
      if (!mounted) return;

      // Mock gateway only — real Paymob charges always come back "pending".
      if (result.isCompleted) {
        setState(() {
          _platformBalance = result.platformBalance ?? _platformBalance;
          _isBlocked = result.isBlocked ?? _isBlocked;
        });
        _rechargeAmountCtrl.clear();
        _snack(
          'Recharged $_currency ${amount.toStringAsFixed(0)} — new balance '
          '$_currency ${_platformBalance.toStringAsFixed(2)}',
          success: true,
        );
        return;
      }

      final paymentUrl = result.paymentUrl;
      if (paymentUrl == null || paymentUrl.isEmpty) {
        _snack('Payment could not be started. Please try again.');
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaymobWebviewScreen(paymentUrl: paymentUrl),
        ),
      );
      if (!mounted) return;
      await _confirmRecharge(result.transactionId, amount);
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _recharging = false);
    }
  }

  /// Polls the backend after the payment webview closes. The backend itself
  /// falls back to asking Paymob directly (transaction inquiry) while
  /// running locally, since Paymob's webhook can't reach a localhost server
  /// — see getRechargeStatus on the backend for details.
  Future<void> _confirmRecharge(String transactionId, double amount) async {
    setState(() => _confirmingPayment = true);
    try {
      RechargeStatusResult? last;
      for (var attempt = 0; attempt < 10; attempt++) {
        last = await sl<DriverRepo>().getRechargeStatus(transactionId);
        if (!mounted) return;
        if (!last.isPending) break;
        await Future.delayed(const Duration(seconds: 2));
      }
      if (!mounted || last == null) return;

      final result = last;
      setState(() {
        _platformBalance = result.platformBalance;
        _isBlocked = result.isBlocked;
      });

      if (last.isCompleted) {
        _rechargeAmountCtrl.clear();
        _snack(
          'Recharged $_currency ${amount.toStringAsFixed(0)} — new balance '
          '$_currency ${last.platformBalance.toStringAsFixed(2)}',
          success: true,
        );
      } else if (last.isFailed) {
        _snack('Payment was not completed.');
      } else {
        _snack(
          "Still confirming your payment — your balance updates "
          "automatically once it clears.",
        );
      }
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _confirmingPayment = false);
    }
  }

  Future<void> _choosePreferred(String method) async {
    if (_preferred == method || _savingPreferred) return;
    setState(() {
      _preferred = method;
      _savingPreferred = true;
    });
    try {
      await sl<DriverRepo>().setPreferredPayoutMethod(method);
      _snack(
        '${method == 'wallet' ? 'Wallet' : 'Bank'} set as payout method',
        success: true,
      );
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _savingPreferred = false);
    }
  }

  Future<bool> _confirm(String msg) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirm'),
            content: Text(msg),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Save')),
            ],
          ),
        ) ??
        false;
  }

  void _snack(String msg, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: success ? Colors.green : null),
    );
  }

  @override
  void dispose() {
    _walletCtrl.dispose();
    _holderCtrl.dispose();
    _bankNameCtrl.dispose();
    _swiftCtrl.dispose();
    _ibanCtrl.dispose();
    _rechargeAmountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('ZA2ZO2A',
            style: TextStyle(
                color: const Color(0xFFC2185B),
                fontWeight: FontWeight.w900,
                fontSize: context.fontPct(16),
                letterSpacing: 1.2)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.heightPct(24)),
                  Text('Payment Settings',
                      style: AppTextStyles.h2(context)
                          .copyWith(fontWeight: FontWeight.w900)),
                  SizedBox(height: context.heightPct(20)),

                  // ── Balance ──
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(context.widthPct(20)),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(context.widthPct(20)),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            blurRadius: 18,
                            offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CURRENT BALANCE',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        SizedBox(height: 8),
                        Text('$_currency ${_balance.toStringAsFixed(2)}',
                            style: AppTextStyles.h1(context)
                                .copyWith(fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  SizedBox(height: context.heightPct(16)),

                  // ── Platform balance (commission ledger — what you owe the
                  // app, distinct from earnings owed to you above) ──
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(context.widthPct(20)),
                    decoration: BoxDecoration(
                      color: _isBlocked ? Colors.red.shade50 : AppColors.background,
                      borderRadius: BorderRadius.circular(context.widthPct(20)),
                      border: _isBlocked
                          ? Border.all(color: AppColors.error)
                          : null,
                      boxShadow: _isBlocked
                          ? null
                          : [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4)),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PLATFORM BALANCE',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        SizedBox(height: 8),
                        Text(
                          '$_currency ${_platformBalance.toStringAsFixed(2)}',
                          style: AppTextStyles.h2(context).copyWith(
                              fontWeight: FontWeight.w900,
                              color: _platformBalance < 0
                                  ? AppColors.error
                                  : AppColors.textPrimary),
                        ),
                        if (_isBlocked) ...[
                          SizedBox(height: 8),
                          Text(
                            "You're blocked from new trip requests until this is settled.",
                            style: TextStyle(
                                fontSize: 11, color: AppColors.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: context.heightPct(16)),
                  _rechargeSection(context),
                  SizedBox(height: context.heightPct(32)),

                  // ── Wallet ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _sectionTitle('E-Wallet'),
                      _preferredChip('wallet'),
                    ],
                  ),
                  SizedBox(height: context.heightPct(12)),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: const Color(0xFFE91E63),
                                borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.account_balance_wallet,
                                color: Colors.white, size: 20),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Meza Wallet',
                                    style: AppTextStyles.bodyMedium(context)
                                        .copyWith(fontWeight: FontWeight.bold)),
                                Text('Instant Digital Payouts',
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 10)),
                              ],
                            ),
                          ),
                        ]),
                        SizedBox(height: 16),
                        _label('WALLET NUMBER'),
                        _input(_walletCtrl, 'Enter wallet number'),
                        SizedBox(height: 16),
                        PressableScale(
                          enabled: !_savingWallet,
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE91E63),
                                disabledBackgroundColor: AppColors.grey300,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50)),
                              ),
                              onPressed: _savingWallet ? null : _saveWallet,
                              child: _savingWallet
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white))
                                  : Text('SAVE WALLET',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.0)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.heightPct(16)),

                  // ── Bank Account ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _sectionTitle('Bank Account'),
                      _preferredChip('bank'),
                    ],
                  ),
                  SizedBox(height: context.heightPct(12)),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: AppColors.grey100,
                                borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.account_balance,
                                color: AppColors.textPrimary, size: 20),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Bank Transfer',
                                    style: AppTextStyles.bodyMedium(context)
                                        .copyWith(fontWeight: FontWeight.bold)),
                                Text('2-3 Business Days',
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 10)),
                              ],
                            ),
                          ),
                        ]),
                        SizedBox(height: 24),
                        _label('ACCOUNT HOLDER NAME'),
                        _input(_holderCtrl, 'Full name'),
                        SizedBox(height: 16),
                        _label('BANK NAME'),
                        _input(_bankNameCtrl, 'e.g. CIB, NBE'),
                        SizedBox(height: 16),
                        _label('SWIFT / BIC'),
                        _input(_swiftCtrl, 'SWIFT code'),
                        SizedBox(height: 16),
                        _label('ACCOUNT NUMBER / IBAN'),
                        _input(_ibanCtrl, 'IBAN or account number'),
                        SizedBox(height: 24),
                        PressableScale(
                          enabled: !_savingBank,
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE91E63),
                                disabledBackgroundColor: AppColors.grey300,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50)),
                              ),
                              onPressed: _savingBank ? null : _saveBank,
                              child: _savingBank
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white))
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: const [
                                        Icon(Icons.lock_outline,
                                            color: Colors.white, size: 16),
                                        SizedBox(width: 8),
                                        Text('SAVE BANK DETAILS',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1.0)),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.heightPct(24)),

                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.pink.shade50,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.security,
                            color: const Color(0xFFE91E63), size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your financial data is encrypted and securely transmitted to the server.',
                            style:
                                TextStyle(fontSize: 10, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.heightPct(40)),
                ],
              ),
            ),
    );
  }

  static const List<double> _quickAmounts = [100, 200, 500];

  Widget _rechargeSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(20)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(20)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RECHARGE BALANCE',
              style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0)),
          SizedBox(height: context.heightPct(12)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in _quickAmounts)
                _AmountChip(
                  label: '${amount.toStringAsFixed(0)} $_currency',
                  selected:
                      _rechargeAmountCtrl.text == amount.toStringAsFixed(0),
                  onTap: () => setState(
                    () => _rechargeAmountCtrl.text =
                        amount.toStringAsFixed(0),
                  ),
                ),
            ],
          ),
          SizedBox(height: context.heightPct(12)),
          _label('AMOUNT ($_currency)'),
          TextField(
            controller: _rechargeAmountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Custom amount',
              hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
              filled: true,
              fillColor: AppColors.grey50,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: context.heightPct(12)),
          _label('PAY WITH'),
          Text(
            "You'll choose card or wallet on Paymob's secure checkout page.",
            style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic),
          ),
          SizedBox(height: context.heightPct(8)),
          Row(
            children: [
              Expanded(
                child: _MethodOption(
                  label: 'Mobile Wallet',
                  selected: _rechargeMethod == 'wallet',
                  onTap: () => setState(() => _rechargeMethod = 'wallet'),
                ),
              ),
              SizedBox(width: context.widthPct(8)),
              Expanded(
                child: _MethodOption(
                  label: 'Card',
                  selected: _rechargeMethod == 'card',
                  onTap: () => setState(() => _rechargeMethod = 'card'),
                ),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(16)),
          PressableScale(
            enabled: !(_recharging || _confirmingPayment),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  disabledBackgroundColor: AppColors.grey300,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                onPressed: (_recharging || _confirmingPayment)
                    ? null
                    : () {
                        final amount =
                            double.tryParse(_rechargeAmountCtrl.text.trim());
                        if (amount == null || amount <= 0) {
                          _snack('Enter a valid amount');
                          return;
                        }
                        _recharge(amount);
                      },
                child: (_recharging || _confirmingPayment)
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text('RECHARGE',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(text,
      style:
          AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold));

  /// "ACTIVE" badge on whichever method payouts currently go to, or a
  /// "USE THIS" button on the other method once it has saved data — lets the
  /// driver choose between wallet/bank without either overwriting the other.
  Widget _preferredChip(String method) {
    final hasData = method == 'wallet' ? _hasWallet : _hasBank;
    if (_preferred == method) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 12, color: Colors.green),
            const SizedBox(width: 4),
            Text('ACTIVE',
                style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700)),
          ],
        ),
      );
    }
    if (!hasData) return const SizedBox.shrink();
    return TextButton(
      onPressed: _savingPreferred ? null : () => _choosePreferred(method),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: Size.zero,
      ),
      child: Text('USE THIS',
          style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFE91E63))),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: EdgeInsets.all(context.widthPct(16)),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(context.widthPct(20)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        child: child,
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: TextStyle(
                fontSize: 9,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0)),
      );

  Widget _input(TextEditingController ctrl, String hint) => TextField(
        controller: ctrl,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
              color: Colors.black38, fontWeight: FontWeight.bold, fontSize: 14),
          filled: true,
          fillColor: AppColors.grey50,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none),
        ),
      );
}

class _AmountChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AmountChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE91E63) : AppColors.grey100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _MethodOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MethodOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.pink.shade50 : AppColors.grey50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFFE91E63) : AppColors.grey200,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: selected ? const Color(0xFFE91E63) : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
