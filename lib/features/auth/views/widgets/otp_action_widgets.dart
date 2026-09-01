part of '../verify_otp_view.dart';

/// Inline error row shown for a wrong/expired code.
class _OtpError extends StatelessWidget {
  final String message;
  const _OtpError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: context.heightPct(16)),
      child: Row(
        children: [
          Icon(Icons.error_outline,
              color: AppColors.error, size: context.fontPct(18)),
          SizedBox(width: context.widthPct(6)),
          Expanded(
            child: Text(message,
                style: AppTextStyles.bodyMedium(context)
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

/// The primary "Verify" button with a busy spinner.
class _OtpButton extends StatelessWidget {
  final bool isLoading;
  final bool enabled;
  final VoidCallback onPressed;
  const _OtpButton({
    required this.isLoading,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      enabled: enabled,
      child: SizedBox(
        width: double.infinity,
        height: context.heightPct(54),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.grey300,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
          ),
          onPressed: enabled ? onPressed : null,
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.white),
                )
              : Text(AppLocalizations.of(context).otpVerify,
                  style: AppTextStyles.button(context)),
        ),
      ),
    );
  }
}

/// Countdown text that becomes a tappable "resend code" link.
class _ResendRow extends StatelessWidget {
  final int secondsLeft;
  final bool resending;
  final VoidCallback onResend;
  const _ResendRow({
    required this.secondsLeft,
    required this.resending,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: secondsLeft > 0
          ? Text(
              l10n.otpResendIn('0:${secondsLeft.toString().padLeft(2, '0')}'),
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.textSecondary),
            )
          : GestureDetector(
              onTap: resending ? null : onResend,
              child: Text(
                resending ? l10n.otpSending : l10n.otpResendCode,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
    );
  }
}
