part of 'where_to_sheet.dart';

/// Tappable "enter destination" search box that opens the search screen.
class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => context.push('/home/search/destination'),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.widthPct(16),
          vertical: context.heightPct(16),
        ),
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: AppColors.textSecondary),
            SizedBox(width: context.widthPct(12)),
            Text(
              l10n.homeEnterDestination,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Home and Work saved-place shortcuts, wired to the HomeCubit.
class _SavedPlacesQuickAccess extends StatelessWidget {
  const _SavedPlacesQuickAccess();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final loaded = state is HomeLoaded ? state : null;
        return Column(
          children: [
            _SavedPlaceTile(
              icon: Icons.home,
              title: l10n.homeSavedHome,
              address: loaded?.savedHomeAddress,
              unsetLabel: l10n.homeSetHomeAddress,
              onTap: () {
                final addr = loaded?.savedHomeAddress;
                if (addr == null) {
                  context.push('/home/search/home');
                } else {
                  context.read<HomeCubit>().selectDestination(
                        addr,
                        coords: loaded?.savedHomeCoords,
                      );
                }
              },
            ),
            _SavedPlaceTile(
              icon: Icons.work,
              title: l10n.homeSavedWork,
              address: loaded?.savedWorkAddress,
              unsetLabel: l10n.homeSetWorkAddress,
              onTap: () {
                final addr = loaded?.savedWorkAddress;
                if (addr == null) {
                  context.push('/home/search/work');
                } else {
                  context.read<HomeCubit>().selectDestination(
                        addr,
                        coords: loaded?.savedWorkCoords,
                      );
                }
              },
            ),
          ],
        );
      },
    );
  }
}

/// A single saved-place list tile (home/work) with a set/unset subtitle.
class _SavedPlaceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? address;
  final String unsetLabel;
  final VoidCallback onTap;
  const _SavedPlaceTile({
    required this.icon,
    required this.title,
    required this.address,
    required this.unsetLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.grey200,
        child: Icon(icon, color: AppColors.textPrimary),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium(context)
            .copyWith(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        address ?? unsetLabel,
        style: AppTextStyles.bodySmall(context).copyWith(
          color: address == null ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
      onTap: onTap,
    );
  }
}
