part of 'emergency_contact_dialog.dart';

/// Circular icon + title at the top of the add/edit contact sheet.
class _ContactSheetHeader extends StatelessWidget {
  final bool isEditing;
  const _ContactSheetHeader({required this.isEditing});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Center(
          child: Container(
            padding: EdgeInsets.all(context.widthPct(14)),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isEditing ? Icons.person_outline : Icons.person_add_alt_1,
              color: AppColors.primary,
              size: context.widthPct(28),
            ),
          ),
        ),
        SizedBox(height: context.heightPct(14)),
        Text(
          isEditing ? l10n.ecEditTitle : l10n.cpAddTrusted,
          textAlign: TextAlign.center,
          style: AppTextStyles.h3(context),
        ),
      ],
    );
  }
}

/// Save (primary) and Cancel (text) buttons for the contact sheet.
class _ContactSheetButtons extends StatelessWidget {
  final bool isEditing;
  final VoidCallback onSave;
  const _ContactSheetButtons({required this.isEditing, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              onPressed: onSave,
              child: Text(
                isEditing ? l10n.actionSave : l10n.ecAddContact,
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
                l10n.actionCancel,
                style: AppTextStyles.button(context).copyWith(
                    color: AppColors.textPrimary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
