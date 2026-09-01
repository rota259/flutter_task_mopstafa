import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/animated_fare_text.dart';
import '../../../../../l10n/app_localizations.dart';
import '../trip_tracking_state.dart';

/// Shared trip summary block: pickup, destination and (when known) fare + km.
class TripSummary extends StatelessWidget {
  final TripTrackingState state;
  const TripSummary({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final t = state.trip;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddrRow(
          icon: Icons.my_location,
          color: AppColors.primary,
          text: t?.origin?.address ?? l10n.tripPickup,
        ),
        SizedBox(height: context.heightPct(8)),
        AddrRow(
          icon: Icons.location_on,
          color: AppColors.darkRed,
          text: t?.destination?.address ?? l10n.tripDestination,
        ),
        if (t?.distanceKm != null || t?.fare != null) ...[
          SizedBox(height: context.heightPct(14)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(16),
              vertical: context.heightPct(14),
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(context.widthPct(14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (t?.fare != null)
                  AnimatedFareText(
                    value: t!.fare!,
                    style: TextStyle(
                      fontSize: context.fontPct(26),
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                if (t?.distanceKm != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.route_outlined,
                          size: context.widthPct(16),
                          color: AppColors.textSecondary),
                      SizedBox(width: context.widthPct(4)),
                      Text('${t!.distanceKm!.toStringAsFixed(1)} km',
                          style: AppTextStyles.bodySmall(context)
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class AddrRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const AddrRow({super.key, required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(context.widthPct(6)),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: context.widthPct(14)),
        ),
        SizedBox(width: context.widthPct(10)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: context.heightPct(3)),
            child: Text(text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium(context)),
          ),
        ),
      ],
    );
  }
}
