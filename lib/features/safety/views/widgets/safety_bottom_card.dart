part of '../safety_view.dart';

class _BottomCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BottomCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(context.widthPct(16)),
        decoration: BoxDecoration(
          color: AppColors.grey50,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
          border: Border.all(color: AppColors.grey200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(context.widthPct(8)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.widthPct(8)),
              ),
              child: Icon(icon, color: AppColors.primary, size: context.widthPct(20)),
            ),
            SizedBox(height: context.heightPct(8)),
            Text(title, style: AppTextStyles.bodyMedium(context).copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: context.heightPct(2)),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Safety resources (new — dummy content, no backend yet) ────────────────
