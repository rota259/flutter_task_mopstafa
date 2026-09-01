part of '../profile_view.dart';

/// A tappable personal-info row (icon, label, value) with optional check
/// badge and divider.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;
  final bool showCheck;
  final VoidCallback onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.showDivider,
    required this.showCheck,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(16),
              vertical: context.heightPct(16),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.grey400, size: context.widthPct(20)),
                SizedBox(width: context.widthPct(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: AppColors.textSecondary,
                          fontSize: context.fontPct(11),
                        ),
                      ),
                      SizedBox(height: context.heightPct(2)),
                      Text(
                        value,
                        style: AppTextStyles.bodyLarge(context).copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showCheck)
                  Container(
                    padding: EdgeInsets.all(context.widthPct(4)),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: Icon(Icons.check,
                        color: AppColors.primary, size: context.fontPct(12)),
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: AppColors.grey100,
            indent: context.widthPct(52),
          ),
      ],
    );
  }
}
