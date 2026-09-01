import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/trip_bottom_sheet.dart';
import '../../cubit/safety_cubit.dart';
import '../../data/models/emergency_contact_model.dart';

/// Add/edit a trusted emergency contact. Pass [existing] to edit in place;
/// leave it null to add a new one. Saves straight to [SafetyCubit], which
/// persists it to SharedPreferences.
Future<void> showEmergencyContactDialog(
  BuildContext context, {
  EmergencyContactModel? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => BlocProvider.value(
      value: context.read<SafetyCubit>(),
      child: _EmergencyContactSheet(existing: existing),
    ),
  );
}

class _EmergencyContactSheet extends StatefulWidget {
  final EmergencyContactModel? existing;
  const _EmergencyContactSheet({this.existing});

  @override
  State<_EmergencyContactSheet> createState() =>
      _EmergencyContactSheetState();
}

class _EmergencyContactSheetState extends State<_EmergencyContactSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.existing?.name);
  late final _phoneController =
      TextEditingController(text: widget.existing?.phone);
  late final _relationController =
      TextEditingController(text: widget.existing?.relation);

  bool get _isEditing => widget.existing != null;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<SafetyCubit>();
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final relation = _relationController.text.trim();

    if (_isEditing) {
      cubit.updateContact(widget.existing!.copyWith(
        name: name,
        phone: phone,
        relation: relation.isEmpty ? AppLocalizations.of(context).ecTrustedContact : relation,
      ));
    } else {
      cubit.addContact(name: name, phone: phone, relation: relation);
    }
    Navigator.pop(context);
  }

  InputDecoration _decoration(BuildContext context,
      {required String label, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.grey50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.widthPct(14)),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lift the sheet above the keyboard so the fields stay visible.
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: TripBottomSheet(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: EdgeInsets.all(context.widthPct(14)),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isEditing ? Icons.person_outline : Icons.person_add_alt_1,
                    color: AppColors.primary,
                    size: context.widthPct(28),
                  ),
                ),
              ),
              SizedBox(height: context.heightPct(14)),
              Text(
                _isEditing ? AppLocalizations.of(context).ecEditTitle : AppLocalizations.of(context).cpAddTrusted,
                textAlign: TextAlign.center,
                style: AppTextStyles.h3(context),
              ),
              SizedBox(height: context.heightPct(20)),
              TextFormField(
                controller: _nameController,
                decoration: _decoration(context, label: AppLocalizations.of(context).ecName),
                style: AppTextStyles.bodyMedium(context),
                validator: Validators.name,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: context.heightPct(14)),
              TextFormField(
                controller: _phoneController,
                decoration: _decoration(context,
                    label: AppLocalizations.of(context).ecPhone, hint: '01XXXXXXXXX'),
                style: AppTextStyles.bodyMedium(context),
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: context.heightPct(14)),
              TextFormField(
                controller: _relationController,
                decoration: _decoration(context,
                    label: AppLocalizations.of(context).ecRelation,
                    hint: AppLocalizations.of(context).ecRelationHint),
                style: AppTextStyles.bodyMedium(context),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
              ),
              SizedBox(height: context.heightPct(22)),
              PressableScale(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.widthPct(50)),
                      ),
                    ),
                    onPressed: _save,
                    child: Text(
                      _isEditing ? AppLocalizations.of(context).actionSave : AppLocalizations.of(context).ecAddContact,
                      style: AppTextStyles.button(context)
                          .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.heightPct(10)),
              PressableScale(
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      AppLocalizations.of(context).actionCancel,
                      style: AppTextStyles.button(context)
                          .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
