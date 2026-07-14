import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../utils/responsive.dart';

/// A friendly, consistent empty-state placeholder: a soft icon badge, a title
/// and a supporting message, with an optional call-to-action. Shared across
/// trip history, notifications and saved-locations so every empty screen reads
/// the same way.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: context.widthPct(32)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.widthPct(96),
              height: context.widthPct(96),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: context.widthPct(44), color: AppColors.primary),
            ),
            SizedBox(height: context.heightPct(20)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.h3(context)
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: context.heightPct(8)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: context.heightPct(24)),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.widthPct(28),
                    vertical: context.heightPct(12),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.widthPct(50)),
                  ),
                ),
                onPressed: onAction,
                child: Text(actionLabel!, style: AppTextStyles.button(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
