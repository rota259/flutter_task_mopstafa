part of '../manage_saved_locations_view.dart';

/// Prompts for a new label for a saved location; returns the trimmed value.
Future<String?> _showRenameDialog(BuildContext context, SavedLocation loc) {
  final controller = TextEditingController(text: loc.label);
  final l10n = AppLocalizations.of(context);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.savedRenameTitle),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: l10n.savedLabel),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
        TextButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: Text(l10n.actionSave),
        ),
      ],
    ),
  );
}

/// Confirms deletion of a saved location; returns true when confirmed.
Future<bool?> _showDeleteConfirm(BuildContext context, SavedLocation loc) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.savedDeleteTitle),
      content: Text(l10n.savedDeleteBody(_savedTitle(loc.label))),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel)),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.savedDelete, style: TextStyle(color: AppColors.error)),
        ),
      ],
    ),
  );
}
