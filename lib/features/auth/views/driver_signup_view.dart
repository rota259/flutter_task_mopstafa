import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import 'widgets/auth_primary_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../data/models/auth_model.dart';
import 'verify_otp_view.dart';
import 'widgets/auth_nav.dart';

part 'widgets/driver_signup_fields.dart';

/// Driver sign-up: rider fields + licenseNumber + vehicleInfo
/// → POST /register (role=driver).
class DriverSignupView extends StatefulWidget {
  const DriverSignupView({super.key});

  @override
  State<DriverSignupView> createState() => _DriverSignupViewState();
}

class _DriverSignupViewState extends State<DriverSignupView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _license = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _plate = TextEditingController();
  final _color = TextEditingController();
  final _year = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _license, _make,
        _model, _plate, _color, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().registerDriver(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        licenseNumber: _license.text.trim(),
        vehicleInfo: VehicleInfo(
          make: _make.text.trim(),
          model: _model.text.trim(),
          plate: _plate.text.trim(),
          color: _color.text.trim(),
          year: _year.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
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
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => context.pop(),
            ),
            title: Text(AppLocalizations.of(context).dsuTitle, style: AppTextStyles.h3(context)),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.widthPct(24)),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DriverSignupFields(
                      name: _name,
                      phone: _phone,
                      email: _email,
                      password: _password,
                      license: _license,
                      make: _make,
                      model: _model,
                      color: _color,
                      year: _year,
                      plate: _plate,
                      obscure: _obscure,
                      onToggleObscure: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                    SizedBox(height: context.heightPct(28)),
                    AuthPrimaryButton(
                      label: AppLocalizations.of(context).dsuCreateAccount,
                      isLoading: isLoading,
                      onPressed: () => _submit(context),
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
}
