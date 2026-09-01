part of '../trip_details_view.dart';

/// Status badge + fare, with date and distance info rows.
class _StatusCard extends StatelessWidget {
  final TripModel trip;
  const _StatusCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cancelled = trip.isCancelled;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.widthPct(10),
                  vertical: context.heightPct(6),
                ),
                decoration: BoxDecoration(
                  color: cancelled ? AppColors.error : AppColors.success,
                  borderRadius: BorderRadius.circular(context.widthPct(6)),
                ),
                child: Text(
                  cancelled ? l10n.tdCancelled : l10n.tdCompleted,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                trip.price > 0 ? 'EGP ${trip.price.toStringAsFixed(2)}' : '—',
                style: AppTextStyles.h2(context)
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (trip.date.isNotEmpty) ...[
            SizedBox(height: context.heightPct(12)),
            _InfoRow(
              icon: Icons.event,
              label: l10n.tdDate,
              value:
                  '${trip.date}${trip.time.isNotEmpty ? '  •  ${trip.time}' : ''}',
            ),
          ],
          if (trip.distanceKm != null) ...[
            SizedBox(height: context.heightPct(8)),
            _InfoRow(
              icon: Icons.straighten,
              label: l10n.tdDistance,
              value: '${trip.distanceKm!.toStringAsFixed(1)} km',
            ),
          ],
        ],
      ),
    );
  }
}

/// Driver and rider participants with their ratings.
class _PeopleCard extends StatelessWidget {
  final TripModel trip;
  const _PeopleCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tdPeople,
              style: AppTextStyles.h3(context)
                  .copyWith(fontWeight: FontWeight.bold)),
          if (trip.driverName != null) ...[
            SizedBox(height: context.heightPct(12)),
            _Person(
              role: l10n.roleDriver,
              name: trip.driverName!,
              rating: trip.driverRating,
            ),
          ],
          if (trip.riderName != null) ...[
            SizedBox(height: context.heightPct(12)),
            _Person(
              role: l10n.roleRider,
              name: trip.riderName!,
              rating: trip.riderRating,
            ),
          ],
        ],
      ),
    );
  }
}
