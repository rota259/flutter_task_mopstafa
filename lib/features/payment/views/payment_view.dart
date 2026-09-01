import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../injection_container.dart';
import '../../driver/driver_payment/views/paymob_webview_screen.dart';
import '../../wallet/data/wallet_models.dart';
import '../../wallet/data/wallet_repo.dart';

/// Rider wallet: real balance (can go negative from cancellation fees),
/// recharge through the shared Paymob/mock gateway, and transaction history.
/// Reuses the driver recharge screen's pattern (quick-amount chips, webview +
/// poll) — see driver_payment_view.dart.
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
          AppLocalizations.of(context).walletRechargedMsg(_currency, amount.toStringAsFixed(0)) +
          '$_currency ${_balance.toStringAsFixed(2)}',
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
          AppLocalizations.of(context).walletRechargedMsg(_currency, amount.toStringAsFixed(0)) +
          '$_currency ${last.balance.toStringAsFixed(2)}',
          success: true,
        );
        unawaited(_loadData());
      } else if (last.isFailed) {
        _snack(AppLocalizations.of(context).walletPaymentNotCompleted);
      } else {
        _snack(
          AppLocalizations.of(context).walletStillConfirming,
        );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isNegative = _balance < 0;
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

                      // ── Balance card ──
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(context.widthPct(24)),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isNegative
                                ? [const Color(0xFFB71C1C), const Color(0xFFE23030)]
                                : [const Color(0xFFE23030), const Color(0xFFFF6B6B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(context.widthPct(20)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.walletBalanceLabel,
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: context.fontPct(11),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2)),
                            SizedBox(height: context.heightPct(8)),
                            Text(
                              '$_currency ${_balance.toStringAsFixed(2)}',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: context.fontPct(36),
                                  fontWeight: FontWeight.bold),
                            ),
                            if (isNegative) ...[
                              SizedBox(height: context.heightPct(8)),
                              Text(
                                AppLocalizations.of(context).walletNegativeBalance,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: context.fontPct(12)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: context.heightPct(16)),

                      _rechargeSection(context),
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
                              .map((t) => _TransactionCard(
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

  Widget _rechargeSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(20)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.walletRechargeBalance,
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
                  selected: _rechargeAmountCtrl.text == amount.toStringAsFixed(0),
                  onTap: () => setState(
                    () => _rechargeAmountCtrl.text = amount.toStringAsFixed(0),
                  ),
                ),
            ],
          ),
          SizedBox(height: context.heightPct(12)),
          TextField(
            controller: _rechargeAmountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.walletCustomAmount(_currency),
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
          Row(
            children: [
              Expanded(
                child: _MethodOption(
                  label: l10n.walletMobileWallet,
                  selected: _rechargeMethod == 'wallet',
                  onTap: () => setState(() => _rechargeMethod = 'wallet'),
                ),
              ),
              SizedBox(width: context.widthPct(8)),
              Expanded(
                child: _MethodOption(
                  label: l10n.walletCardMethod,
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
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.grey300,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.widthPct(50))),
                ),
                onPressed: (_recharging || _confirmingPayment)
                    ? null
                    : () {
                        final amount =
                            double.tryParse(_rechargeAmountCtrl.text.trim());
                        if (amount == null || amount <= 0) {
                          _snack(AppLocalizations.of(context).walletInvalidAmount);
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
                    : Text(l10n.walletRecharge,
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
}

class _TransactionCard extends StatelessWidget {
  final WalletTransactionModel transaction;
  final String currency;

  const _TransactionCard({required this.transaction, required this.currency});

  @override
  Widget build(BuildContext context) {
    final isDebit = transaction.isDebit;
    final sign = isDebit ? '-' : '+';
    return Container(
      margin: EdgeInsets.only(bottom: context.heightPct(10)),
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(18)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(10)),
            decoration: BoxDecoration(
              color: isDebit ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDebit ? Icons.arrow_upward : Icons.arrow_downward,
              color: isDebit ? AppColors.error : const Color(0xFF388E3C),
              size: context.widthPct(20),
            ),
          ),
          SizedBox(width: context.widthPct(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge(context)
                        .copyWith(fontWeight: FontWeight.bold)),
                if (transaction.createdAt != null)
                  Text(
                    transaction.createdAt!.toLocal().toString().split('.').first,
                    style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          Text(
            '$sign$currency ${transaction.amount.toStringAsFixed(2)}',
            style: AppTextStyles.bodyLarge(context).copyWith(
              fontWeight: FontWeight.bold,
              color: isDebit ? AppColors.error : const Color(0xFF388E3C),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AmountChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.grey100,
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

  const _MethodOption({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.grey50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppColors.primary : AppColors.grey200),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: selected ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
