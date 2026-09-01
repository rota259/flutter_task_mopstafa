part of '../login_view.dart';

/// Logo, "Welcome Back" title and subtitle at the top of the login screen.
class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: context.widthPct(60),
            height: context.widthPct(60),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEB),
              borderRadius: BorderRadius.circular(context.widthPct(18)),
            ),
            child: Icon(Icons.local_taxi_rounded,
                color: AppColors.primary, size: context.widthPct(30)),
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
      ],
    );
  }
}

/// Email and password labelled fields for the login form.
class _LoginFields extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscure;
  final VoidCallback onToggleObscure;
  const _LoginFields({
    required this.emailController,
    required this.passwordController,
    required this.obscure,
    required this.onToggleObscure,
  });

  Widget _label(BuildContext context, String text) => Text(
        text,
        style: AppTextStyles.bodyMedium(context).copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary.withValues(alpha: 0.8),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, l10n.authEmail),
        SizedBox(height: context.heightPct(8)),
        CustomTextField(
          controller: emailController,
          hintText: l10n.authEmailHint,
          prefixIcon: Icon(Icons.email_outlined, color: AppColors.grey400),
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
        ),
        SizedBox(height: context.heightPct(20)),
        _label(context, l10n.authPassword),
        SizedBox(height: context.heightPct(8)),
        CustomTextField(
          controller: passwordController,
          hintText: l10n.authPasswordHint,
          prefixIcon: Icon(Icons.lock_outline_rounded, color: AppColors.grey400),
          obscureText: obscure,
          validator: Validators.password,
          suffixIcon: IconButton(
            icon: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.grey400,
            ),
            onPressed: onToggleObscure,
          ),
        ),
      ],
    );
  }
}

/// The "no account? Sign up" prompt plus a "become a driver" link.
class _LoginFooter extends StatelessWidget {
  final bool isLoading;
  const _LoginFooter({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AuthBottomPrompt(
          prompt: l10n.authNoAccountPrompt,
          action: l10n.authSignUp,
          onTap: isLoading ? null : () => context.push('/signup'),
        ),
        SizedBox(height: context.heightPct(8)),
        Center(
          child: GestureDetector(
            onTap: isLoading ? null : () => context.push('/signup/driver'),
            child: Text(
              l10n.authBecomeDriver,
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
