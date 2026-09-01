part of '../verify_otp_view.dart';

/// Title and "sent to" email caption above the OTP boxes.
class _OtpHeader extends StatelessWidget {
  final String email;
  const _OtpHeader({required this.email});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.otpVerifyTitle, style: AppTextStyles.h1(context)),
        SizedBox(height: context.heightPct(8)),
        Text.rich(
          TextSpan(
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary),
            children: [
              TextSpan(text: '${l10n.otpSentTo}\n'),
              TextSpan(
                text: email,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The visual 6-box row driven by the current [code] string.
class _OtpBoxes extends StatelessWidget {
  final String code;
  final int length;
  final bool hasError;
  const _OtpBoxes({
    required this.code,
    required this.length,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final boxSize = context.widthPct(46);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(length, (i) {
        final filled = i < code.length;
        final isActive = i == code.length;
        final borderColor = hasError
            ? AppColors.error
            : (filled || isActive)
                ? AppColors.primary
                : AppColors.grey300;
        return Container(
          width: boxSize,
          height: boxSize * 1.15,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.grey50,
            borderRadius: BorderRadius.circular(context.widthPct(12)),
            border: Border.all(
              color: borderColor,
              width: isActive || hasError ? 2 : 1,
            ),
          ),
          child: Text(
            filled ? code[i] : '',
            style: AppTextStyles.h2(context).copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        );
      }),
    );
  }
}

/// Zero-size text field that actually captures the digits (paste + backspace).
class _HiddenOtpField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focus;
  final int length;
  final ValueChanged<String> onChanged;
  const _HiddenOtpField({
    required this.controller,
    required this.focus,
    required this.length,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 0,
      width: 0,
      child: Opacity(
        opacity: 0,
        child: TextField(
          controller: controller,
          focusNode: focus,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: length,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(length),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
