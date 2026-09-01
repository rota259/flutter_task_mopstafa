part of 'app_drawer.dart';

/// The scrollable list of drawer destinations, including the Safety Center
/// section and the "earn with us" banner.
class _DrawerMenu extends StatelessWidget {
  const _DrawerMenu();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: EdgeInsets.symmetric(vertical: context.heightPct(8)),
      children: [
        _DrawerItem(
          icon: Icons.credit_card_outlined,
          iconColor: AppColors.primary,
          title: l10n.drawerPayments,
          onTap: () => context.push('/payment'),
        ),
        _DrawerItem(
          icon: Icons.notifications_none_outlined,
          iconColor: AppColors.primary,
          title: l10n.drawerNotifications,
          onTap: () => context.push('/notifications'),
        ),
        _DrawerItem(
          icon: Icons.person_outline,
          iconColor: AppColors.primary,
          title: l10n.drawerAccount,
          onTap: () => context.push('/profile'),
        ),
        _DrawerItem(
          icon: Icons.history,
          iconColor: AppColors.primary,
          title: l10n.drawerTripHistory,
          onTap: () => context.push('/trips'),
        ),
        _DrawerItem(
          icon: Icons.settings_outlined,
          iconColor: AppColors.primary,
          title: l10n.settingsTitle,
          onTap: () => context.push('/settings'),
        ),
        _DrawerItem(
          icon: Icons.swap_horiz,
          iconColor: AppColors.primary,
          title: l10n.drawerBecomeDriver,
          onTap: () => context.push('/signup/driver'),
        ),
        _DrawerItem(
          icon: Icons.help_outline,
          iconColor: AppColors.primary,
          title: l10n.drawerHelpSupport,
          onTap: () => context.push('/help'),
        ),
        const _SafetySection(),
        SizedBox(height: context.heightPct(16)),
        const _EarnBanner(),
      ],
    );
  }
}
