import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'widgets/auth_nav.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        // Stay silent while signup / verify-otp (pushed above) drive the shared
        // AuthCubit; only react when login is the visible route.
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        if (state is Authenticated) {
          routeByRole(context, state.user);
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
            centerTitle: true,
            title: Text(
              l10n.appName,
              style: AppTextStyles.h2(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: context.fontPct(20),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: context.widthPct(24)),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: context.heightPct(24)),
                    Center(
                      child: Container(
                        width: context.widthPct(60),
                        height: context.widthPct(60),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEB),
                          borderRadius:
                              BorderRadius.circular(context.widthPct(18)),
                        ),
                        child: Icon(
                          Icons.local_taxi_rounded,
                          color: AppColors.primary,
                          size: context.widthPct(30),
                        ),
                      ),
                    ),
                    SizedBox(height: context.heightPct(24)),
                    Text(
                      l10n.authWelcomeBack,
                      style: AppTextStyles.h1(context).copyWith(
                        fontSize: context.fontPct(28),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: context.heightPct(8)),
                    Text(
                      l10n.authLoginSubtitle,
                      style: AppTextStyles.bodyMedium(context)
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    SizedBox(height: context.heightPct(32)),

                    _label(context, l10n.authEmail),
                    SizedBox(height: context.heightPct(8)),
                    CustomTextField(
                      controller: _emailController,
                      hintText: l10n.authEmailHint,
                      prefixIcon: Icon(Icons.email_outlined,
                          color: AppColors.grey400),
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    SizedBox(height: context.heightPct(20)),

                    _label(context, l10n.authPassword),
                    SizedBox(height: context.heightPct(8)),
                    CustomTextField(
                      controller: _passwordController,
                      hintText: l10n.authPasswordHint,
                      prefixIcon: Icon(Icons.lock_outline_rounded,
                          color: AppColors.grey400),
                      obscureText: _obscure,
                      validator: Validators.password,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.grey400,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    SizedBox(height: context.heightPct(32)),

                    PressableScale(
                      enabled: !isLoading,
                      child: SizedBox(
                        width: double.infinity,
                        height: context.heightPct(56),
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
                          // Disabled while a request is in flight (no double-submit).
                          onPressed: isLoading ? null : () => _submit(context),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  l10n.authLogin,
                                  style: AppTextStyles.button(context).copyWith(
                                    fontSize: context.fontPct(18),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.heightPct(24)),

                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Text(
                            l10n.authNoAccountPrompt,
                            style: AppTextStyles.bodyMedium(context)
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          GestureDetector(
                            onTap: isLoading
                                ? null
                                : () => context.push('/signup'),
                            child: Text(
                              l10n.authSignUp,
                              style: AppTextStyles.bodyMedium(context).copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: context.heightPct(8)),
                    Center(
                      child: GestureDetector(
                        onTap: isLoading
                            ? null
                            : () => context.push('/signup/driver'),
                        child: Text(
                          l10n.authBecomeDriver,
                          style: AppTextStyles.bodyMedium(context).copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.heightPct(24)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _label(BuildContext context, String text) => Text(
        text,
        style: AppTextStyles.bodyMedium(context).copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary.withValues(alpha: 0.8),
        ),
      );
}
