import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';

/// The gradient wallet balance card at the top of the payment screen.
class WalletBalanceCard extends StatelessWidget {
  final double balance;
  final String currency;

  const WalletBalanceCard({
    super.key,
    required this.balance,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isNegative = balance < 0;
    return Container(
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
            '$currency ${balance.toStringAsFixed(2)}',
            style: TextStyle(
                color: Colors.white,
                fontSize: context.fontPct(36),
                fontWeight: FontWeight.bold),
          ),
          if (isNegative) ...[
            SizedBox(height: context.heightPct(8)),
            Text(
              l10n.walletNegativeBalance,
              style: TextStyle(color: Colors.white, fontSize: context.fontPct(12)),
            ),
          ],
        ],
      ),
    );
  }
}
