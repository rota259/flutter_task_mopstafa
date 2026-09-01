import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';
import '../trip_tracking_state.dart';
import 'trip_buttons.dart';
import 'trip_summary.dart';

/// Panel shown while the ride is in progress (heading to destination).
class TripInProgressPanel extends StatelessWidget {
  final TripTrackingState state;
  const TripInProgressPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(context.widthPct(8)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.navigation_rounded,
                  color: AppColors.primary, size: context.widthPct(20)),
            ),
            SizedBox(width: context.widthPct(12)),
            Expanded(
              child: Text(l10n.tripOnTheWay, style: AppTextStyles.h3(context)),
            ),
            TripChatButton(state: state),
          ],
        ),
        SizedBox(height: context.heightPct(14)),
        AddrRow(
          icon: Icons.location_on,
          color: AppColors.darkRed,
          text: state.trip?.destination?.address ?? l10n.tripDestination,
        ),
      ],
    );
  }
}

/// Panel shown after the trip was cancelled.
class TripCancelledPanel extends StatelessWidget {
  final TripTrackingState state;
  const TripCancelledPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: EdgeInsets.all(context.widthPct(14)),
            decoration: BoxDecoration(
              color: AppColors.darkRed.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close_rounded,
                color: AppColors.darkRed, size: context.widthPct(32)),
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        Text(l10n.tripCancelled,
            textAlign: TextAlign.center, style: AppTextStyles.h3(context)),
        if (state.trip?.cancelReason != null) ...[
          SizedBox(height: context.heightPct(6)),
          Text(l10n.tripCancelReason(state.trip!.cancelReason ?? ''),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(color: AppColors.textSecondary)),
        ],
        SizedBox(height: context.heightPct(18)),
        TripPrimaryButton(
            label: l10n.tripBackToHome, onPressed: () => context.go('/home')),
      ],
    );
  }
}
