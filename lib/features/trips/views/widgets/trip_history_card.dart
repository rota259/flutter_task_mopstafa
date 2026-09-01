import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../data/models/trip_model.dart';

/// A single trip rendered as its own self-contained, tappable card. Shared by
/// the rider history, the driver history screen and the driver home history
/// panel so every list uses one consistent, real-data card.
class TripHistoryCard extends StatelessWidget {
  final TripModel trip;
  final VoidCallback? onTap;

  const TripHistoryCard({super.key, required this.trip, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cancelled = trip.isCancelled;
    final statusColor = cancelled ? AppColors.error : AppColors.success;
    final when = '${trip.date}${trip.time.isNotEmpty ? ', ${trip.time}' : ''}';

    return PressableScale(
      enabled: onTap != null,
      child: Container(
      margin: EdgeInsets.only(bottom: context.heightPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.widthPct(20)),
          child: Padding(
            padding: EdgeInsets.all(context.widthPct(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: date + price + status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        when.isEmpty ? 'Trip' : when,
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          trip.price > 0
                              ? 'EGP ${trip.price.toStringAsFixed(0)}'
                              : '—',
                          style: AppTextStyles.h3(context)
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: context.heightPct(4)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.widthPct(8),
                            vertical: context.heightPct(4),
                          ),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius:
                                BorderRadius.circular(context.widthPct(4)),
                          ),
                          child: Text(
                            cancelled ? 'Cancelled' : 'Completed',
                            style: AppTextStyles.bodySmall(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: context.fontPct(11),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: context.heightPct(16)),

                // ── Route
                Row(
                  children: [
                    Column(
                      children: [
                        Icon(Icons.circle,
                            color: AppColors.primary, size: context.fontPct(10)),
                        Container(
                          width: 2,
                          height: context.heightPct(28),
                          color: AppColors.grey300,
                        ),
                        Icon(Icons.location_on,
                            color: AppColors.grey500,
                            size: context.fontPct(12)),
                      ],
                    ),
                    SizedBox(width: context.widthPct(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _LocationText(label: AppLocalizations.of(context).tripPickup, value: trip.pickup),
                          SizedBox(height: context.heightPct(16)),
                          _LocationText(label: AppLocalizations.of(context).tdDropoff, value: trip.dropoff),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right,
                        color: AppColors.grey500, size: context.fontPct(20)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _LocationText extends StatelessWidget {
  final String label;
  final String value;

  const _LocationText({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall(context)
              .copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              AppTextStyles.bodyMedium(context).copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
