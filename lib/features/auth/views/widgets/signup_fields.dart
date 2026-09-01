part of '../signup_view.dart';

/// The four sign-up form fields (name, phone, email, password).
class _SignupFields extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController password;
  final bool obscure;
  final VoidCallback onToggleObscure;
  const _SignupFields({
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.obscure,
    required this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        CustomTextField(
          controller: name,
          hintText: l10n.authFullName,
          prefixIcon: const Icon(Icons.person_outline),
          validator: Validators.name,
        ),
        SizedBox(height: context.heightPct(16)),
        CustomTextField(
          controller: phone,
          hintText: l10n.authPhoneHint,
          prefixIcon: const Icon(Icons.phone_outlined),
          keyboardType: TextInputType.phone,
          validator: Validators.phone,
        ),
        SizedBox(height: context.heightPct(16)),
        CustomTextField(
          controller: email,
          hintText: l10n.authEmailAddressHint,
          prefixIcon: const Icon(Icons.email_outlined),
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
        ),
        SizedBox(height: context.heightPct(16)),
        CustomTextField(
          controller: password,
          hintText: l10n.authPassword,
          prefixIcon: const Icon(Icons.lock_outline),
          obscureText: obscure,
          validator: Validators.password,
          suffixIcon: IconButton(
            icon: Icon(obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            onPressed: onToggleObscure,
          ),
        ),
      ],
    );
  }
}
