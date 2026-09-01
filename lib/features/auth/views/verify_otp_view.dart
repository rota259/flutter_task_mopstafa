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

part 'widgets/otp_widgets.dart';
part 'widgets/otp_action_widgets.dart';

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
    context.read<AuthCubit>().verifyOtp(userId: widget.args.userId, otp: _code);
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
                  _OtpHeader(email: widget.args.email),
                  SizedBox(height: context.heightPct(32)),
                  GestureDetector(
                    onTap: () => _focus.requestFocus(),
                    child: _OtpBoxes(
                      code: _code,
                      length: _otpLength,
                      hasError: _error != null,
                    ),
                  ),
                  _HiddenOtpField(
                    controller: _controller,
                    focus: _focus,
                    length: _otpLength,
                    onChanged: _onChanged,
                  ),
                  if (_error != null) _OtpError(message: _error!),
                  SizedBox(height: context.heightPct(28)),
                  _OtpButton(
                    isLoading: isLoading,
                    enabled: !isLoading && _code.length == _otpLength,
                    onPressed: _submit,
                  ),
                  SizedBox(height: context.heightPct(20)),
                  _ResendRow(
                    secondsLeft: _secondsLeft,
                    resending: _resending,
                    onResend: _resend,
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
