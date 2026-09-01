import 'package:flutter/material.dart';

import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/trip_bottom_sheet.dart';
import '../../../data/models/trip_models.dart';
import '../trip_tracking_state.dart';
import 'trip_accepted_panel.dart';
import 'trip_completed_panel.dart';
import 'trip_progress_panels.dart';
import 'trip_requested_panel.dart';

/// The status-driven bottom card: picks the right panel for the trip status
/// and animates transitions between them.
class TripStatusPanel extends StatelessWidget {
  final TripTrackingState state;
  const TripStatusPanel({super.key, required this.state});

  Widget _panelFor(TripStatus status) {
    return switch (status) {
      TripStatus.requested => TripRequestedPanel(state: state),
      TripStatus.accepted => TripAcceptedPanel(state: state),
      TripStatus.inProgress => TripInProgressPanel(state: state),
      TripStatus.completed => TripCompletedPanel(state: state),
      TripStatus.cancelled => TripCancelledPanel(state: state),
      TripStatus.unknown => TripRequestedPanel(state: state),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      child: TripBottomSheet(
        padding: EdgeInsets.fromLTRB(
          context.widthPct(20),
          context.heightPct(14),
          context.widthPct(20),
          context.heightPct(20),
        ),
        child: SingleChildScrollView(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(state.status),
              child: _panelFor(state.status),
            ),
          ),
        ),
      ),
    );
  }
}
