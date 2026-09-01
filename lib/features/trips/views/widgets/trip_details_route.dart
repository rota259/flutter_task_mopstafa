part of '../trip_details_view.dart';

/// The pickup → drop-off route card with the vertical connector.
class _RouteCard extends StatelessWidget {
  final TripModel trip;
  const _RouteCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tdRoute,
              style: AppTextStyles.h3(context)
                  .copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: context.heightPct(12)),
          Row(
            children: [
              Column(
                children: [
                  Icon(Icons.circle,
                      color: AppColors.primary, size: context.fontPct(12)),
                  Container(
                    width: 2,
                    height: context.heightPct(32),
                    color: AppColors.grey300,
                  ),
                  Icon(Icons.location_on,
                      color: AppColors.grey500, size: context.fontPct(14)),
                ],
              ),
              SizedBox(width: context.widthPct(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _labelled(context, l10n.tripPickup, trip.pickup),
                    SizedBox(height: context.heightPct(18)),
                    _labelled(context, l10n.tdDropoff, trip.dropoff),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _labelled(BuildContext context, String label, String value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label,
          style: AppTextStyles.bodySmall(context)
              .copyWith(color: AppColors.textSecondary)),
      Text(value,
          style: AppTextStyles.bodyMedium(context)
              .copyWith(fontWeight: FontWeight.w500)),
    ],
  );
}
