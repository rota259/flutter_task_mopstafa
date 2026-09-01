part of 'app_drawer.dart';

/// A primary drawer row with a rounded icon badge and a chevron.
class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
      leading: Container(
        padding: EdgeInsets.all(context.widthPct(8)),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(context.widthPct(12)),
        ),
        child: Icon(icon, color: iconColor, size: context.widthPct(20)),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge(context)
            .copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.grey400,
        size: context.widthPct(20),
      ),
      onTap: () {
        context.pop();
        onTap();
      },
    );
  }
}

/// A denser, indented sub-item used under the Safety Center section.
class _SubDrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SubDrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.widthPct(28),
        vertical: 0,
      ),
      dense: true,
      leading: Icon(
        icon,
        size: context.widthPct(20),
        color: AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium(context)
            .copyWith(color: AppColors.textPrimary),
      ),
      onTap: () {
        context.pop();
        onTap();
      },
    );
  }
}
