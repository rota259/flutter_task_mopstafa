import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../cubit/safety_cubit.dart';
import '../../data/models/emergency_contact_model.dart';

/// Add/edit a trusted emergency contact. Pass [existing] to edit in place;
/// leave it null to add a new one. Saves straight to [SafetyCubit], which
/// persists it to SharedPreferences.
Future<void> showEmergencyContactDialog(
  BuildContext context, {
  EmergencyContactModel? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: context.read<SafetyCubit>(),
      child: _EmergencyContactDialog(existing: existing),
    ),
  );
}

class _EmergencyContactDialog extends StatefulWidget {
  final EmergencyContactModel? existing;
  const _EmergencyContactDialog({this.existing});

  @override
  State<_EmergencyContactDialog> createState() =>
      _EmergencyContactDialogState();
}

class _EmergencyContactDialogState extends State<_EmergencyContactDialog> {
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
        relation: relation.isEmpty ? 'Trusted contact' : relation,
      ));
    } else {
      cubit.addContact(name: name, phone: phone, relation: relation);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit trusted contact' : 'Add trusted contact'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: Validators.name,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '01XXXXXXXXX',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _relationController,
              decoration: const InputDecoration(
                labelText: 'Relation (optional)',
                hintText: 'Wife, Brother, Friend…',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: _save,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
