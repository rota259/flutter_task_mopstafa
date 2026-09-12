import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';
import '../trip_tracking_state.dart';
import 'trip_buttons.dart';
import 'trip_cancel_sheet.dart';
import 'trip_pulse_widgets.dart';

/// Panel shown after a driver accepts: driver card, ETA, PIN, cancel.
class TripAcceptedPanel extends StatelessWidget {
  final TripTrackingState state;
  const TripAcceptedPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final driver = state.driver;
    final pin = state.trip?.pin;
    final eta = state.etaMinutes;
    // Once the driver confirms arrival the status flips to `arrived` (folded
    // into TripStatus.accepted for panel routing) — surface it in the heading
    // instead of still saying "on the way". Hide the ETA once arrived.
    final arrived = state.trip?.rawStatus.toLowerCase().trim() == 'arrived';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                arrived ? l10n.tripDriverArrived : l10n.tripDriverOnWay,
                style: AppTextStyles.h3(context),
              ),
            ),
            TripChatButton(state: state),
            if (eta != null && !arrived) _EtaBadge(eta: eta),
          ],
        ),
        SizedBox(height: context.heightPct(14)),
        Container(
          padding: EdgeInsets.all(context.widthPct(12)),
          decoration: BoxDecoration(
            color: AppColors.grey50,
            borderRadius: BorderRadius.circular(context.widthPct(14)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: context.widthPct(24),
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Icon(Icons.person, color: AppColors.primary),
              ),
              SizedBox(width: context.widthPct(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(driver?.name ?? 'Your driver',
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.bold)),
                    if (driver != null && driver.vehicleLabel.isNotEmpty)
                      Text(driver.vehicleLabel,
                          style: AppTextStyles.bodySmall(context)),
                    if (driver?.plate != null && driver!.plate!.isNotEmpty)
                      Text(l10n.tripPlate(driver.plate ?? ''),
                          style: AppTextStyles.bodySmall(context)),
                  ],
                ),
              ),
              if (driver?.rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded,
                        color: AppColors.warning, size: context.widthPct(18)),
                    Text(driver!.rating!.toStringAsFixed(1),
                        style: AppTextStyles.bodyMedium(context)
                            .copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
            ],
          ),
        ),
        SizedBox(height: context.heightPct(16)),
        if (pin != null && pin.isNotEmpty) TripPulsingPinCard(pin: pin),
        SizedBox(height: context.heightPct(16)),
        TripOutlinedButton(
          label: l10n.tripCancelTrip,
          onPressed: state.actionInFlight ? null : () => confirmCancelTrip(context),
        ),
      ],
    );
  }
}

class _EtaBadge extends StatelessWidget {
  final int eta;
  const _EtaBadge({required this.eta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.widthPct(10),
        vertical: context.heightPct(6),
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.widthPct(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time_rounded,
              size: context.widthPct(14), color: AppColors.primary),
          SizedBox(width: context.widthPct(4)),
          // ETA is an estimate (driver→pickup distance), not backend ETA.
          Text('~$eta min',
              style: AppTextStyles.bodySmall(context).copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
