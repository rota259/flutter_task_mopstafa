part of 'app_drawer.dart';

/// The Safety Center block: section label, a header tile and quick sub-items.
class _SafetySection extends StatelessWidget {
  const _SafetySection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: context.widthPct(20),
            top: context.heightPct(20),
            bottom: context.heightPct(8),
          ),
          child: Text(
            l10n.drawerSafetyCenter,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: context.widthPct(12)),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(context.widthPct(16)),
          ),
          child: ListTile(
            leading: Icon(Icons.shield_outlined, color: AppColors.primary),
            title: Text(
              l10n.drawerSafetyServices,
              style: AppTextStyles.bodyLarge(context)
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            onTap: () {},
          ),
        ),
        SizedBox(height: context.heightPct(4)),
        _SubDrawerItem(
          icon: Icons.contact_emergency_outlined,
          title: l10n.drawerCallEmergencyContacts,
          onTap: () => context.push('/safety'),
        ),
        _SubDrawerItem(
          icon: Icons.emergency_outlined,
          title: l10n.drawerCall122,
          // Direct dial — shares the same tel: launch as the in-screen button.
          onTap: () => EmergencyCallService.call122(),
        ),
        _SubDrawerItem(
          icon: Icons.support_agent_outlined,
          title: l10n.drawerSafetySupport,
          onTap: () => context.push('/safety'),
        ),
      ],
    );
  }
}

/// Orange "earn with us" promo banner at the bottom of the menu.
class _EarnBanner extends StatelessWidget {
  const _EarnBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.widthPct(12)),
      padding: EdgeInsets.all(context.widthPct(14)),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(context.widthPct(16)),
      ),
      child: Row(
        children: [
          Icon(Icons.trending_up, color: Colors.orange.shade700),
          SizedBox(width: context.widthPct(10)),
          Text(
            l10n.drawerEarnWithUs,
            style: AppTextStyles.bodyMedium(context).copyWith(
              color: Colors.orange.shade800,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: context.widthPct(8)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(8),
              vertical: context.heightPct(2),
            ),
            decoration: BoxDecoration(
              color: Colors.orange.shade700,
              borderRadius: BorderRadius.circular(context.widthPct(4)),
            ),
            child: Text(
              l10n.drawerNew,
              style: TextStyle(
                color: Colors.white,
                fontSize: context.fontPct(10),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
