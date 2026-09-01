part of 'save_location_sheet.dart';

class _LabelChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LabelChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: context.heightPct(12)),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.grey100,
            borderRadius: BorderRadius.circular(context.widthPct(12)),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  size: context.widthPct(22)),
              SizedBox(height: context.heightPct(4)),
              Text(
                label,
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Home / Work / Other selector row.
class _LabelChipsRow extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  const _LabelChipsRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        _LabelChip(
          icon: Icons.home_outlined,
          label: l10n.homeSavedHome,
          selected: selected == 'home',
          onTap: () => onSelect('home'),
        ),
        SizedBox(width: context.widthPct(10)),
        _LabelChip(
          icon: Icons.work_outline,
          label: l10n.homeSavedWork,
          selected: selected == 'work',
          onTap: () => onSelect('work'),
        ),
        SizedBox(width: context.widthPct(10)),
        _LabelChip(
          icon: Icons.push_pin_outlined,
          label: l10n.saveLocationOther,
          selected: selected == '__other__',
          onTap: () => onSelect('__other__'),
        ),
      ],
    );
  }
}

/// The Save (enabled once a label is resolved) and Skip buttons.
class _SaveSkipButtons extends StatelessWidget {
  final String? resolvedLabel;
  final VoidCallback onSave;
  final VoidCallback onSkip;
  const _SaveSkipButtons({
    required this.resolvedLabel,
    required this.onSave,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PressableScale(
          enabled: resolvedLabel != null,
          child: SizedBox(
            height: context.heightPct(52),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.grey300,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.widthPct(50)),
                ),
              ),
              onPressed: resolvedLabel == null ? null : onSave,
              child: Text(l10n.actionSave, style: AppTextStyles.button(context)),
            ),
          ),
        ),
        SizedBox(height: context.heightPct(8)),
        TextButton(
          onPressed: onSkip,
          child: Text(
            l10n.saveLocationSkip,
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
