import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';
import '../trip_tracking_cubit.dart';
import '../trip_tracking_state.dart';
import 'trip_buttons.dart';
import 'trip_cancel_sheet.dart';
import 'trip_pulse_widgets.dart';
import 'trip_summary.dart';

/// Panel shown while the app is looking for a driver (or timed out).
class TripRequestedPanel extends StatelessWidget {
  final TripTrackingState state;
  const TripRequestedPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TripSummary(state: state),
        SizedBox(height: context.heightPct(20)),
        if (state.searchTimedOut) ...[
          Icon(Icons.search_off_rounded,
              size: context.widthPct(36), color: AppColors.darkRed),
          SizedBox(height: context.heightPct(8)),
          Text(l10n.tripNoDriversNearby,
              textAlign: TextAlign.center, style: AppTextStyles.h3(context)),
          SizedBox(height: context.heightPct(16)),
          Row(
            children: [
              Expanded(
                child: TripOutlinedButton(
                  label: l10n.actionCancel,
                  onPressed:
                      state.actionInFlight ? null : () => confirmCancelTrip(context),
                ),
              ),
              SizedBox(width: context.widthPct(12)),
              Expanded(
                child: TripPrimaryButton(
                  label: l10n.tripKeepSearching,
                  onPressed: state.actionInFlight
                      ? null
                      : () => context.read<TripTrackingCubit>().retry(),
                ),
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              TripSearchPulseIcon(size: context.widthPct(38)),
              SizedBox(width: context.widthPct(14)),
              Expanded(
                child: Text(l10n.tripLookingForDriver,
                    style: AppTextStyles.h3(context)),
              ),
            ],
          ),
          SizedBox(height: context.heightPct(18)),
          TripOutlinedButton(
            label: l10n.tripCancelRequest,
            onPressed: state.actionInFlight ? null : () => confirmCancelTrip(context),
          ),
        ],
      ],
    );
  }
}
