part of 'app_drawer.dart';

/// Red drawer header showing the signed-in rider's avatar, name and rating.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final user = authState is Authenticated ? authState.user : null;
        final name = user?.name ?? l10n.fallbackUserName;
        final rating = user?.rating;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: context.heightPct(56),
            bottom: context.heightPct(24),
            left: context.widthPct(20),
            right: context.widthPct(20),
          ),
          color: AppColors.primary,
          child: Row(
            children: [
              // Avatar — same source as the profile/settings screens
              // (AuthCubit's user), so it stays in sync everywhere.
              RiderAvatar(
                photoUrl: user?.photoUrl,
                radius: context.widthPct(28),
              ),
              SizedBox(width: context.widthPct(16)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.h3(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: context.heightPct(4)),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.white70,
                        size: context.fontPct(13),
                      ),
                      SizedBox(width: context.widthPct(2)),
                      Text(
                        rating != null
                            ? l10n.homeRating(rating.toStringAsFixed(1))
                            : '',
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
