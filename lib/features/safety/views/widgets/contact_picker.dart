import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/trip_bottom_sheet.dart';
import '../../cubit/safety_cubit.dart';
import 'emergency_contact_dialog.dart';

part 'contact_picker_option_tile.dart';

/// Entry point for the "Add New" action: a small chooser between picking
/// from the device's contacts (permission-gated, see
/// [pickDeviceContactAndSave]) and typing the details manually (the original
/// [showEmergencyContactDialog] form). Both paths save through the same
/// SafetyCubit.addContact → EmergencyContactsRepo.add flow — only the entry
/// point differs.
Future<void> showAddContactOptions(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => TripBottomSheet(
      showHandle: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppLocalizations.of(context).cpAddTrusted,
              style: AppTextStyles.h3(sheetCtx), textAlign: TextAlign.center),
          SizedBox(height: sheetCtx.heightPct(16)),
          _OptionTile(
            icon: Icons.contacts_outlined,
            title: AppLocalizations.of(context).cpChooseFromContacts,
            subtitle: AppLocalizations.of(context).cpPickFromList,
            onTap: () {
              // Pop with the SHEET's context, then continue with the outer
              // context — that's the one holding the SafetyCubit provider.
              Navigator.pop(sheetCtx);
              pickDeviceContactAndSave(context);
            },
          ),
          SizedBox(height: sheetCtx.heightPct(10)),
          _OptionTile(
            icon: Icons.edit_outlined,
            title: AppLocalizations.of(context).cpEnterManually,
            subtitle: AppLocalizations.of(context).cpEnterManuallySub,
            onTap: () {
              Navigator.pop(sheetCtx);
              showEmergencyContactDialog(context);
            },
          ),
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
      context,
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
      SnackBar(
        content: Text(AppLocalizations.of(context).cpCouldNotOpen),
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
      SnackBar(content: Text(AppLocalizations.of(context).cpNoPhone)),
    );
    return;
  }

  final name = (full?.displayName ?? picked.displayName).trim();
  final phone = phones.first.number.trim();

  await cubit.addContact(
    name: name.isEmpty ? AppLocalizations.of(context).cpUnnamed : name,
    phone: phone,
  );
}

void _showPermissionDeniedSnack(
  BuildContext context,
  ScaffoldMessengerState messenger, {
  required bool permanentlyDenied,
}) {
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        permanentlyDenied
            ? AppLocalizations.of(context).cpPermDisabled
            : AppLocalizations.of(context).cpPermNeeded,
      ),
      action: SnackBarAction(
        label: AppLocalizations.of(context).cpOpenSettings,
        onPressed: () => openAppSettings(),
      ),
      duration: const Duration(seconds: 6),
    ),
  );
}

