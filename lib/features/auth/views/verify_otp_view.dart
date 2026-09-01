import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'widgets/auth_nav.dart';

/// Arguments handed to [VerifyOtpView] via the router's `extra`.
class OtpArgs {
  final String userId;
  final String email;
  final bool isDriver;
  const OtpArgs({
    required this.userId,
    required this.email,
    required this.isDriver,
  });
}

/// 6-digit OTP entry after sign-up. Verifies via POST /verify-otp; on success
/// the shared [AuthCubit] flips to [Authenticated] and we route by role.
/// Handles wrong/expired codes and a rate-limited resend.
class VerifyOtpView extends StatefulWidget {
  final OtpArgs args;
  const VerifyOtpView({super.key, required this.args});

  @override
  State<VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<VerifyOtpView> {
  static const int _otpLength = 6;
  static const int _resendCooldown = 60; // seconds

  final _controller = TextEditingController();
  final _focus = FocusNode();

  Timer? _timer;
  int _secondsLeft = _resendCooldown;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    // Focus the hidden field so the keyboard opens immediately.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _code => _controller.text;

  void _onChanged(String value) {
    if (_error != null) setState(() => _error = null);
    setState(() {}); // repaint boxes
    if (value.length == _otpLength) _submit();
  }

  void _submit() {
    if (_code.length != _otpLength) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().verifyOtp(
          userId: widget.args.userId,
          otp: _code,
        );
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _resending) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await context.read<AuthCubit>().resendOtp(userId: widget.args.userId);
      if (!mounted) return;
      _controller.clear();
      _startCountdown();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).otpNewCodeSent)),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = AppLocalizations.of(context).otpResendFailed);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          routeByRole(context, state.user);
        } else if (state is AuthFailure) {
          // Wrong / expired code — surface inline and let the user retry.
          setState(() => _error = state.message);
          _controller.clear();
          _focus.requestFocus();
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        final l10n = AppLocalizations.of(context);
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: isLoading ? null : () => Navigator.of(context).pop(),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.widthPct(24)),
              child: Column(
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
                          text: widget.args.email,
                          style: AppTextStyles.bodyMedium(context).copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.heightPct(32)),

                  // Tapping the boxes focuses the hidden input.
                  GestureDetector(
                    onTap: () => _focus.requestFocus(),
                    child: _OtpBoxes(
                      code: _code,
                      length: _otpLength,
                      hasError: _error != null,
                    ),
                  ),

                  // Hidden field that actually captures the digits (handles
                  // paste + backspace natively).
                  SizedBox(
                    height: 0,
                    width: 0,
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        maxLength: _otpLength,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(_otpLength),
                        ],
                        onChanged: _onChanged,
                      ),
                    ),
                  ),

                  if (_error != null) ...[
                    SizedBox(height: context.heightPct(16)),
                    Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: AppColors.error, size: context.fontPct(18)),
                        SizedBox(width: context.widthPct(6)),
                        Expanded(
                          child: Text(
                            _error!,
                            style: AppTextStyles.bodyMedium(context)
                                .copyWith(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: context.heightPct(28)),
                  PressableScale(
                    enabled: !isLoading && _code.length == _otpLength,
                    child: SizedBox(
                      width: double.infinity,
                      height: context.heightPct(54),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.grey300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(context.widthPct(50)),
                          ),
                        ),
                        onPressed: (isLoading || _code.length != _otpLength)
                            ? null
                            : _submit,
                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.4, color: Colors.white),
                              )
                            : Text(l10n.otpVerify,
                                style: AppTextStyles.button(context)),
                      ),
                    ),
                  ),
                  SizedBox(height: context.heightPct(20)),
                  Center(
                    child: _secondsLeft > 0
                        ? Text(
                            l10n.otpResendIn(
                                '0:${_secondsLeft.toString().padLeft(2, '0')}'),
                            style: AppTextStyles.bodyMedium(context)
                                .copyWith(color: AppColors.textSecondary),
                          )
                        : GestureDetector(
                            onTap: _resending ? null : _resend,
                            child: Text(
                              _resending ? l10n.otpSending : l10n.otpResendCode,
                              style: AppTextStyles.bodyMedium(context).copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
