import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../wallet/data/wallet_models.dart';

/// A single wallet transaction row (credit or debit).
class WalletTransactionCard extends StatelessWidget {
  final WalletTransactionModel transaction;
  final String currency;

  const WalletTransactionCard({
    super.key,
    required this.transaction,
    required this.currency,
  });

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
