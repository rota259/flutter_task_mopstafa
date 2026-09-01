part of '../manage_saved_locations_view.dart';

/// The saved-locations list body: skeleton, empty state, list of tiles and a
/// busy overlay.
class _SavedLocationsBody extends StatelessWidget {
  final bool initialLoading;
  final bool busy;
  final ValueChanged<SavedLocation> onRepick;
  final ValueChanged<SavedLocation> onRename;
  final ValueChanged<SavedLocation> onDelete;
  const _SavedLocationsBody({
    required this.initialLoading,
    required this.busy,
    required this.onRepick,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            final saved = state is HomeLoaded
                ? state.savedLocations
                : const <SavedLocation>[];
            if (saved.isEmpty && initialLoading) {
              return const SkeletonList(itemCount: 4);
            }
            if (saved.isEmpty) {
              return EmptyState(
                icon: Icons.location_off_outlined,
                title: l10n.savedEmptyTitle,
                message: l10n.savedEmptyMessage,
              );
            }
            return ListView.separated(
              padding: EdgeInsets.symmetric(
                vertical: context.heightPct(8),
                horizontal: context.widthPct(8),
              ),
              itemCount: saved.length,
              separatorBuilder: (context, index) =>
                  Divider(color: AppColors.grey200, height: 1),
              itemBuilder: (context, i) => _SavedLocationTile(
                loc: saved[i],
                onRepick: () => onRepick(saved[i]),
                onRename: () => onRename(saved[i]),
                onDelete: () => onDelete(saved[i]),
              ),
            );
          },
        ),
        if (busy)
          Container(
            color: Colors.black26,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

/// A single saved-location row with an actions menu.
class _SavedLocationTile extends StatelessWidget {
  final SavedLocation loc;
  final VoidCallback onRepick;
  final VoidCallback onRename;
  final VoidCallback onDelete;
  const _SavedLocationTile({
    required this.loc,
    required this.onRepick,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: Icon(_savedIcon(loc.label), color: AppColors.primary),
      ),
      title: Text(_savedTitle(loc.label),
          style: AppTextStyles.bodyLarge(context)
              .copyWith(fontWeight: FontWeight.bold)),
      subtitle: Text(loc.address,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmall(context)),
      trailing: PopupMenuButton<String>(
        onSelected: (v) {
          if (v == 'repick') onRepick();
          if (v == 'rename') onRename();
          if (v == 'delete') onDelete();
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'repick', child: Text(l10n.savedChangeLocation)),
          PopupMenuItem(value: 'rename', child: Text(l10n.savedRename)),
          PopupMenuItem(value: 'delete', child: Text(l10n.savedDelete)),
        ],
      ),
    );
  }
}

String _savedTitle(String label) {
  switch (label.toLowerCase()) {
    case 'home':
      return 'Home';
    case 'work':
      return 'Work';
    default:
      return label.isEmpty
          ? label
          : label[0].toUpperCase() + label.substring(1);
  }
}

IconData _savedIcon(String label) {
  switch (label.toLowerCase()) {
    case 'home':
      return Icons.home_outlined;
    case 'work':
      return Icons.work_outline;
    default:
      return Icons.push_pin_outlined;
  }
}
