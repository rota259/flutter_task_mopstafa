import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'verify_otp_view.dart';
import 'widgets/auth_bottom_prompt.dart';
import 'widgets/auth_nav.dart';
import 'widgets/auth_primary_button.dart';

part 'widgets/signup_fields.dart';

/// Rider sign-up: name, phone, email, password → POST /register (role=rider).
class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().registerRider(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        // Only the top-most auth route should react — the shared AuthCubit is
        // also observed by login/verify-otp mounted beneath/above this one.
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        if (state is OtpRequired) {
          context.push(
            '/verify-otp',
            extra: OtpArgs(
              userId: state.userId,
              email: state.email,
              isDriver: state.isDriver,
            ),
          );
        } else if (state is AuthFailure) {
          showAuthError(context, state.message);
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
              onPressed: () => context.pop(),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.widthPct(24)),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.authCreateAccount, style: AppTextStyles.h1(context)),
                    SizedBox(height: context.heightPct(8)),
                    Text(
                      l10n.authSignupSubtitle,
                      style: AppTextStyles.bodyMedium(context)
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    SizedBox(height: context.heightPct(28)),
                    _SignupFields(
                      name: _name,
                      phone: _phone,
                      email: _email,
                      password: _password,
                      obscure: _obscure,
                      onToggleObscure: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                    SizedBox(height: context.heightPct(28)),
                    AuthPrimaryButton(
                      label: l10n.authSignUpButton,
                      isLoading: isLoading,
                      onPressed: () => _submit(context),
                    ),
                    SizedBox(height: context.heightPct(20)),
                    AuthBottomPrompt(
                      prompt: l10n.authHaveAccountPrompt,
                      action: l10n.authSignIn,
                      onTap: isLoading ? null : () => context.pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
