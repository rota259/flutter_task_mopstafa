import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

/// The "already have an account? Sign in" / "no account? Sign up" row shared
/// at the bottom of the auth screens.
class AuthBottomPrompt extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback? onTap;

  const AuthBottomPrompt({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          Text(prompt, style: AppTextStyles.bodyMedium(context)),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
