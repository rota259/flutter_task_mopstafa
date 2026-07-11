import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/constants/app_colors.dart';
import '../../cubit/safety_cubit.dart';
import 'emergency_contact_dialog.dart';

/// Entry point for the "Add New" action: a small chooser between picking
/// from the device's contacts (permission-gated, see
/// [pickDeviceContactAndSave]) and typing the details manually (the original
/// [showEmergencyContactDialog] form). Both paths save through the same
/// SafetyCubit.addContact → EmergencyContactsRepo.add flow — only the entry
/// point differs.
Future<void> showAddContactOptions(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.grey200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          ListTile(
            leading: Icon(Icons.contacts_outlined, color: AppColors.primary),
            title: const Text('Choose from Contacts'),
            subtitle: const Text("Pick from your phone's contact list"),
            onTap: () {
              // Pop with the SHEET's context, then continue with the outer
              // context — that's the one holding the SafetyCubit provider.
              Navigator.pop(sheetCtx);
              pickDeviceContactAndSave(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.edit_outlined, color: AppColors.primary),
            title: const Text('Enter Manually'),
            subtitle: const Text('Type the name and phone number'),
            onTap: () {
              Navigator.pop(sheetCtx);
              showEmergencyContactDialog(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Opens the device's native contact picker and saves the selection straight
/// to [SafetyCubit] (local storage via [EmergencyContactsRepo]).
///
/// READ_CONTACTS must be requested at runtime BEFORE touching
/// FlutterContacts: invoking the picker without the grant doesn't show a
/// permission prompt — Android throws a SecurityException that kills the app
/// before Dart's try/catch ever sees it.
Future<void> pickDeviceContactAndSave(BuildContext context) async {
  final cubit = context.read<SafetyCubit>();
  final messenger = ScaffoldMessenger.of(context);

  final status = await Permission.contacts.request();
  // `limited` is iOS 18's partial-access grant — the picker still works with
  // the contacts the user exposed, so treat it as sufficient.
  if (!status.isGranted && !status.isLimited) {
    // Permanently denied means request() returns immediately without showing
    // a prompt — don't loop retrying, just point at app settings.
    _showPermissionDeniedSnack(
      messenger,
      permanentlyDenied: status.isPermanentlyDenied,
    );
    return;
  }

  Contact? picked;
  try {
    picked = await FlutterContacts.openExternalPick();
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text("Couldn't open your contacts. Please try again."),
      ),
    );
    return;
  }

  // User cancelled the picker — not an error, nothing to do.
  if (picked == null) return;

  // openExternalPick() returns a minimal Contact; fetch full details
  // (phones) by id since the picker result alone may omit them.
  Contact? full;
  try {
    full = await FlutterContacts.getContact(picked.id);
  } catch (_) {
    full = picked;
  }
  final phones = full?.phones ?? picked.phones;

  if (phones.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(content: Text('That contact has no phone number.')),
    );
    return;
  }

  final name = (full?.displayName ?? picked.displayName).trim();
  final phone = phones.first.number.trim();

  await cubit.addContact(
    name: name.isEmpty ? 'Unnamed contact' : name,
    phone: phone,
  );
}

void _showPermissionDeniedSnack(
  ScaffoldMessengerState messenger, {
  required bool permanentlyDenied,
}) {
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        permanentlyDenied
            ? 'Contacts permission is disabled. Enable it from app settings '
                'to pick a contact.'
            : 'Contacts permission is needed to pick from your contacts.',
      ),
      action: SnackBarAction(
        label: 'Open Settings',
        onPressed: () => openAppSettings(),
      ),
      duration: const Duration(seconds: 6),
    ),
  );
}
