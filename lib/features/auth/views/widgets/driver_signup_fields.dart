part of '../driver_signup_view.dart';

/// The two form sections of the driver sign-up: personal details and the
/// licence + vehicle fields.
class _DriverSignupFields extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController license;
  final TextEditingController make;
  final TextEditingController model;
  final TextEditingController color;
  final TextEditingController year;
  final TextEditingController plate;
  final bool obscure;
  final VoidCallback onToggleObscure;
  const _DriverSignupFields({
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.license,
    required this.make,
    required this.model,
    required this.color,
    required this.year,
    required this.plate,
    required this.obscure,
    required this.onToggleObscure,
  });

  Widget _section(BuildContext context, String title) => Padding(
        padding: EdgeInsets.only(bottom: context.heightPct(12)),
        child: Text(title,
            style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.w800)),
      );

  Widget _gap(BuildContext context) => SizedBox(height: context.heightPct(14));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section(context, l10n.dsuYourDetails),
        CustomTextField(
          controller: name,
          hintText: l10n.authFullName,
          prefixIcon: const Icon(Icons.person_outline),
          validator: Validators.name,
        ),
        _gap(context),
        CustomTextField(
          controller: phone,
          hintText: l10n.dsuPhoneHint,
          prefixIcon: const Icon(Icons.phone_outlined),
          keyboardType: TextInputType.phone,
          validator: Validators.phone,
        ),
        _gap(context),
        CustomTextField(
          controller: email,
          hintText: l10n.dsuEmailHint,
          prefixIcon: const Icon(Icons.email_outlined),
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
        ),
        _gap(context),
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
        SizedBox(height: context.heightPct(20)),
        _section(context, l10n.dsuLicenseVehicle),
        CustomTextField(
          controller: license,
          hintText: l10n.dsuLicenseNumber,
          prefixIcon: const Icon(Icons.badge_outlined),
          validator: (v) => Validators.required(v, field: 'License number'),
        ),
        _gap(context),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: make,
                hintText: l10n.dsuMake,
                validator: (v) => Validators.required(v, field: 'Make'),
              ),
            ),
            SizedBox(width: context.widthPct(12)),
            Expanded(
              child: CustomTextField(
                controller: model,
                hintText: l10n.dsuModel,
                validator: (v) => Validators.required(v, field: 'Model'),
              ),
            ),
          ],
        ),
        _gap(context),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: color,
                hintText: l10n.dsuColor,
                validator: (v) => Validators.required(v, field: 'Color'),
              ),
            ),
            SizedBox(width: context.widthPct(12)),
            Expanded(
              child: CustomTextField(
                controller: year,
                hintText: l10n.dsuYear,
                keyboardType: TextInputType.number,
                validator: Validators.year,
              ),
            ),
          ],
        ),
        _gap(context),
        CustomTextField(
          controller: plate,
          hintText: l10n.dsuPlate,
          prefixIcon: const Icon(Icons.confirmation_number_outlined),
          validator: (v) => Validators.required(v, field: 'Plate'),
        ),
      ],
    );
  }
}
