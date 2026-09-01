import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../l10n/app_localizations.dart';
import 'wallet_chips.dart';

/// The recharge card: quick amounts, custom amount, method and submit button.
class WalletRechargeSection extends StatelessWidget {
  final TextEditingController amountController;
  final String currency;
  final List<double> quickAmounts;
  final String method;
  final bool busy;
  final VoidCallback onChanged;
  final ValueChanged<String> onMethodChanged;
  final VoidCallback onSubmit;

  const WalletRechargeSection({
    super.key,
    required this.amountController,
    required this.currency,
    required this.quickAmounts,
    required this.method,
    required this.busy,
    required this.onChanged,
    required this.onMethodChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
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
              for (final amount in quickAmounts)
                WalletAmountChip(
                  label: '${amount.toStringAsFixed(0)} $currency',
                  selected: amountController.text == amount.toStringAsFixed(0),
                  onTap: () {
                    amountController.text = amount.toStringAsFixed(0);
                    onChanged();
                  },
                ),
            ],
          ),
          SizedBox(height: context.heightPct(12)),
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              hintText: l10n.walletCustomAmount(currency),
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
                child: WalletMethodOption(
                  label: l10n.walletMobileWallet,
                  selected: method == 'wallet',
                  onTap: () => onMethodChanged('wallet'),
                ),
              ),
              SizedBox(width: context.widthPct(8)),
              Expanded(
                child: WalletMethodOption(
                  label: l10n.walletCardMethod,
                  selected: method == 'card',
                  onTap: () => onMethodChanged('card'),
                ),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(16)),
          PressableScale(
            enabled: !busy,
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
                onPressed: busy ? null : onSubmit,
                child: busy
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
