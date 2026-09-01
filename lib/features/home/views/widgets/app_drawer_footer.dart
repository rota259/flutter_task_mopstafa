part of 'app_drawer.dart';

/// Drawer footer: app version on the left, sign-out on the right.
class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.widthPct(20),
        vertical: context.heightPct(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Za2zo2a v2.4.0',
            style: AppTextStyles.bodySmall(context)
                .copyWith(color: AppColors.textSecondary),
          ),
          PressableScale(
            onTap: () async {
              await context.read<AuthCubit>().logout();
              if (context.mounted) context.go('/login');
            },
            child: Row(
              children: [
                Icon(
                  Icons.logout,
                  color: AppColors.primary,
                  size: context.fontPct(16),
                ),
                SizedBox(width: context.widthPct(4)),
                Text(
                  l10n.settingsSignOut,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
