part of '../search_location_view.dart';

/// The search text field with a clear button.
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.all(context.widthPct(16)),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(icon: const Icon(Icons.clear), onPressed: onClear)
              : null,
          filled: true,
          fillColor: AppColors.grey100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.widthPct(12)),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// "Pick on map" entry available for destination, home and work.
class _PickOnMapTile extends StatelessWidget {
  final VoidCallback onTap;
  const _PickOnMapTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Icon(Icons.map_outlined, color: AppColors.primary),
        ),
        title: Text(l10n.searchPickOnMap,
            style: AppTextStyles.bodyLarge(context)
                .copyWith(fontWeight: FontWeight.bold)),
        subtitle: Text(l10n.searchPickOnMapSubtitle,
            style: AppTextStyles.bodySmall(context)),
        onTap: onTap,
      ),
    );
  }
}

/// Saved-place quick-select shown for destination search before typing.
class _SavedPlacesSection extends StatelessWidget {
  final ValueChanged<SavedLocation> onTap;
  const _SavedPlacesSection({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final saved = state is HomeLoaded
            ? state.savedLocations
            : const <SavedLocation>[];
        if (saved.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(context.widthPct(16), 0,
                  context.widthPct(16), context.heightPct(4)),
              child: Text(l10n.searchSavedPlaces,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  )),
            ),
            ...saved.map(
              (loc) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Icon(_labelIcon(loc.label), color: AppColors.primary),
                ),
                title: Text(_labelTitle(loc.label),
                    style: AppTextStyles.bodyLarge(context)
                        .copyWith(fontWeight: FontWeight.bold)),
                subtitle: Text(loc.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall(context)),
                onTap: () => onTap(loc),
              ),
            ),
            Divider(color: AppColors.grey200, height: 1),
          ],
        );
      },
    );
  }
}
