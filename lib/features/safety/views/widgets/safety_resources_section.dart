part of '../safety_view.dart';

class _SafetyResourcesSection extends StatelessWidget {
  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final ok = await launchUrl(uri);
      if (!ok) throw Exception('launch returned false');
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).safetyCouldNotOpenLink)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).safetyResources,
          style: AppTextStyles.bodySmall(context).copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(context.widthPct(12)),
          ),
          child: Column(
            children: [
              _ResourceRow(
                icon: Icons.support_agent_outlined,
                title: AppLocalizations.of(context).safetyReportComplaint,
                // TODO: replace with the real complaints/report hotline number.
                subtitle: AppLocalizations.of(context).safetyHotline,
                showDivider: true,
                onTap: () => _launch(context, Uri(scheme: 'tel', path: '19970')),
              ),
              _ResourceRow(
                icon: Icons.policy_outlined,
                title: AppLocalizations.of(context).safetyPolicy,
                // TODO: replace with the real safety policy URL.
                subtitle: 'za2zo2a.app/safety-policy',
                showDivider: true,
                onTap: () => _launch(
                  context,
                  Uri.parse('https://za2zo2a.app/safety-policy'),
                ),
              ),
              _ResourceRow(
                icon: Icons.verified_user_outlined,
                title: AppLocalizations.of(context).safetyInsurance,
                // TODO: replace with the real insurance info URL.
                subtitle: 'za2zo2a.app/insurance',
                showDivider: false,
                onTap: () =>
                    _launch(context, Uri.parse('https://za2zo2a.app/insurance')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Same icon/title/subtitle/chevron row style used across the app's
/// info/settings lists (profile, help & support) — kept local to this file
/// to avoid coupling the safety feature to profile/.
class _ResourceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showDivider;
  final VoidCallback onTap;

  const _ResourceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.showDivider,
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
              vertical: context.heightPct(14),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(context.widthPct(8)),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: context.widthPct(18)),
                ),
                SizedBox(width: context.widthPct(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: context.heightPct(2)),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.grey400, size: context.widthPct(20)),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: AppColors.grey100, indent: context.widthPct(52)),
      ],
    );
  }
}
