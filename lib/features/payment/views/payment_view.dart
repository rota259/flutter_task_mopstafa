import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../injection_container.dart';
import '../../driver/driver_payment/views/paymob_webview_screen.dart';
import '../../wallet/data/wallet_models.dart';
import '../../wallet/data/wallet_repo.dart';
import 'widgets/wallet_balance_card.dart';
import 'widgets/wallet_recharge_section.dart';
import 'widgets/wallet_transaction_card.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({super.key});

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  final _rechargeAmountCtrl = TextEditingController();
  static const List<double> _quickAmounts = [50, 100, 200];

  bool _loading = true;
  double _balance = 0;
  String _currency = 'EGP';
  List<WalletTransactionModel> _transactions = const [];

  bool _recharging = false;
  bool _confirmingPayment = false;
  String _rechargeMethod = 'wallet';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _rechargeAmountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        sl<WalletRepo>().getWallet(),
        sl<WalletRepo>().getTransactions(),
      ]);
      if (!mounted) return;
      final wallet = results[0] as WalletModel;
      final transactions = results[1] as List<WalletTransactionModel>;
      setState(() {
        _balance = wallet.balance;
        _currency = wallet.currency;
        _transactions = transactions;
        _loading = false;
      });
    } on ApiError {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _recharge(double amount) async {
    if (_recharging || amount <= 0) return;
    setState(() => _recharging = true);
    try {
      final result = await sl<WalletRepo>().initiateRecharge(
        amount: amount,
        method: _rechargeMethod,
      );
      if (!mounted) return;

      // Mock gateway only — real Paymob charges always come back "pending".
      if (result.isCompleted) {
        setState(() => _balance = result.balance ?? _balance);
        _rechargeAmountCtrl.clear();
        _snack(
          '${AppLocalizations.of(context).walletRechargedMsg(_currency, amount.toStringAsFixed(0))}$_currency ${_balance.toStringAsFixed(2)}',
          success: true,
        );
        unawaited(_loadData());
        return;
      }

      final paymentUrl = result.paymentUrl;
      if (paymentUrl == null || paymentUrl.isEmpty) {
        _snack(AppLocalizations.of(context).walletPaymentFailed);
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

  Future<void> _confirmRecharge(String transactionId, double amount) async {
    setState(() => _confirmingPayment = true);
    try {
      RechargeStatusResult? last;
      for (var attempt = 0; attempt < 10; attempt++) {
        last = await sl<WalletRepo>().getRechargeStatus(transactionId);
        if (!mounted) return;
        if (!last.isPending) break;
        await Future.delayed(const Duration(seconds: 2));
      }
      if (!mounted || last == null) return;

      setState(() => _balance = last!.balance);

      if (last.isCompleted) {
        _rechargeAmountCtrl.clear();
        _snack(
          '${AppLocalizations.of(context).walletRechargedMsg(_currency, amount.toStringAsFixed(0))}$_currency ${last.balance.toStringAsFixed(2)}',
          success: true,
        );
        unawaited(_loadData());
      } else if (last.isFailed) {
        _snack(AppLocalizations.of(context).walletPaymentNotCompleted);
      } else {
        _snack(AppLocalizations.of(context).walletStillConfirming);
      }
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _confirmingPayment = false);
    }
  }

  void _snack(String msg, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: success ? Colors.green : null),
    );
  }

  void _onSubmitRecharge() {
    final amount = double.tryParse(_rechargeAmountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      _snack(AppLocalizations.of(context).walletInvalidAmount);
      return;
    }
    _recharge(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.grey50,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: context.heightPct(16)),
                      Row(
                        children: [
                          Icon(Icons.account_balance_wallet,
                              color: AppColors.primary,
                              size: context.widthPct(26)),
                          SizedBox(width: context.widthPct(8)),
                          Text(l10n.walletTitle,
                              style: AppTextStyles.h2(context).copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: context.heightPct(16)),
                      WalletBalanceCard(balance: _balance, currency: _currency),
                      SizedBox(height: context.heightPct(16)),
                      WalletRechargeSection(
                        amountController: _rechargeAmountCtrl,
                        currency: _currency,
                        quickAmounts: _quickAmounts,
                        method: _rechargeMethod,
                        busy: _recharging || _confirmingPayment,
                        onChanged: () => setState(() {}),
                        onMethodChanged: (m) =>
                            setState(() => _rechargeMethod = m),
                        onSubmit: _onSubmitRecharge,
                      ),
                      SizedBox(height: context.heightPct(28)),
                      Text(l10n.walletRecentTransactions,
                          style: AppTextStyles.h3(context)
                              .copyWith(fontWeight: FontWeight.bold)),
                      SizedBox(height: context.heightPct(12)),
                      if (_transactions.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(l10n.walletNoTransactions,
                                style: AppTextStyles.bodyMedium(context)
                                    .copyWith(color: AppColors.textSecondary)),
                          ),
                        )
                      else
                        Column(
                          children: _transactions
                              .map((t) => WalletTransactionCard(
                                    transaction: t,
                                    currency: _currency,
                                  ))
                              .toList(),
                        ),
                      SizedBox(height: context.heightPct(24)),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
