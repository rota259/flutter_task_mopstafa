part of 'destination_sheet.dart';

/// A pickup/destination row: coloured dot, label and an optional clear button.
class _LocationField extends StatelessWidget {
  final IconData icon;
  final Color dotColor;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  const _LocationField({
    required this.icon,
    required this.dotColor,
    required this.label,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.widthPct(12)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.heightPct(12)),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(context.widthPct(7)),
              decoration: BoxDecoration(
                color: dotColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: dotColor, size: context.widthPct(16)),
            ),
            SizedBox(width: context.widthPct(12)),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyLarge(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close,
                    color: AppColors.textSecondary, size: context.widthPct(20)),
              ),
          ],
        ),
      ),
    );
  }
}

/// The confirm-request button; disabled until a fare is known.
class _ConfirmButton extends StatelessWidget {
  final bool enabled;
  final bool requesting;
  final VoidCallback onPressed;
  const _ConfirmButton({
    required this.enabled,
    required this.requesting,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PressableScale(
      enabled: enabled,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.grey300,
            padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
          ),
          onPressed: enabled ? onPressed : null,
          child: requesting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.white))
              : Text(l10n.bookingConfirmRequest,
                  style: AppTextStyles.button(context).copyWith(
                      color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
