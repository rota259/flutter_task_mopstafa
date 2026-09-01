part of '../search_location_view.dart';

/// The results area: unavailable message, empty prompt, or the results list.
class _SearchResults extends StatelessWidget {
  final List<PlaceSuggestion> results;
  final bool isLoading;
  final bool unavailable;
  final ValueChanged<PlaceSuggestion> onSelect;
  const _SearchResults({
    required this.results,
    required this.isLoading,
    required this.unavailable,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (unavailable) return _centered(context, l10n.searchUnavailable);
    if (results.isEmpty && !isLoading) {
      return _centered(context, l10n.searchPrompt);
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, i) {
        final place = results[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.grey200,
            child: Icon(Icons.location_on, color: AppColors.textSecondary),
          ),
          title: Text(
            place.text.isNotEmpty ? place.text : place.placeName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyLarge(context)
                .copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(place.placeName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall(context)),
          onTap: () => onSelect(place),
        );
      },
    );
  }

  Widget _centered(BuildContext context, String text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.grey500)),
        ),
      );
}

String _labelTitle(String label) {
  switch (label.toLowerCase()) {
    case 'home':
      return 'Home';
    case 'work':
      return 'Work';
    default:
      return label[0].toUpperCase() + label.substring(1);
  }
}

IconData _labelIcon(String label) {
  switch (label.toLowerCase()) {
    case 'home':
      return Icons.home_outlined;
    case 'work':
      return Icons.work_outline;
    default:
      return Icons.push_pin_outlined;
  }
}
