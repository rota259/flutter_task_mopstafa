part of 'home_top_bar.dart';

/// Red pill that opens the navigation drawer.
class _MenuButton extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  const _MenuButton({required this.scaffoldKey});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => scaffoldKey.currentState?.openDrawer(),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.widthPct(14),
          vertical: context.heightPct(10),
        ),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(context.widthPct(10)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu, color: Colors.white, size: context.widthPct(20)),
            SizedBox(width: context.widthPct(8)),
            Flexible(
              child: Text(
                'Za2zo2a',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyLarge(context).copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Notifications button with an unread-count badge.
class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final unread = state is NotificationsLoaded ? state.unreadCount : 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            MapFloatingButton(
              icon: Icons.notifications_none_outlined,
              onTap: () => context.push('/notifications'),
            ),
            if (unread > 0)
              Positioned(
                top: -context.heightPct(2),
                right: -context.widthPct(2),
                child: Container(
                  padding: EdgeInsets.all(context.widthPct(3)),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  constraints: BoxConstraints(
                    minWidth: context.widthPct(16),
                    minHeight: context.widthPct(16),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: context.fontPct(9),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// White "Safety" pill that opens the full safety hub.
class _SafetyButton extends StatelessWidget {
  const _SafetyButton();

  @override
  Widget build(BuildContext context) {
    // "Call Emergency Contacts" per the drawer's Safety Center entry of the
    // same name — both open the same full safety hub (SOS, Call 122, live
    // location share, contacts, audio record).
    return GestureDetector(
      onTap: () => context.push('/safety'),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.widthPct(12),
          vertical: context.heightPct(10),
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(context.widthPct(10)),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield_outlined,
                color: AppColors.primary, size: context.widthPct(18)),
            SizedBox(width: context.widthPct(4)),
            Flexible(
              child: Text(
                'Safety',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
