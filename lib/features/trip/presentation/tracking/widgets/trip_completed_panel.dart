import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/animated_fare_text.dart';
import '../../../../../l10n/app_localizations.dart';
import '../trip_tracking_cubit.dart';
import '../trip_tracking_state.dart';
import 'trip_buttons.dart';

/// Panel shown after a completed trip: fare, rating stars, comment, submit.
/// Owns the local rating + comment input state.
class TripCompletedPanel extends StatefulWidget {
  final TripTrackingState state;
  const TripCompletedPanel({super.key, required this.state});

  @override
  State<TripCompletedPanel> createState() => _TripCompletedPanelState();
}

class _TripCompletedPanelState extends State<TripCompletedPanel> {
  final _commentController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    if (state.rated) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded,
              color: AppColors.success, size: context.widthPct(44)),
          SizedBox(height: context.heightPct(10)),
          Text(l10n.tripThanksFeedback, style: AppTextStyles.h3(context)),
          SizedBox(height: context.heightPct(16)),
          TripPrimaryButton(
              label: l10n.actionDone, onPressed: () => context.go('/home')),
        ],
      );
    }
    final fare = state.trip?.fare;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.tripCompleted, style: AppTextStyles.h3(context)),
        if (fare != null) ...[
          SizedBox(height: context.heightPct(8)),
          AnimatedFareText(
            value: fare,
            style: TextStyle(
              fontSize: context.fontPct(28),
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
        SizedBox(height: context.heightPct(18)),
        Text(l10n.tripRateYourDriver, style: AppTextStyles.bodyLarge(context)),
        SizedBox(height: context.heightPct(8)),
        Center(
          child: RatingBar.builder(
            initialRating: _rating.toDouble(),
            minRating: 1,
            allowHalfRating: false,
            itemCount: 5,
            itemBuilder: (context, index) =>
                Icon(Icons.star_rounded, color: AppColors.warning),
            onRatingUpdate: (v) => _rating = v.toInt(),
          ),
        ),
        SizedBox(height: context.heightPct(14)),
        TextField(
          controller: _commentController,
          style: AppTextStyles.bodyMedium(context),
          decoration: InputDecoration(
            hintText: l10n.tripAddComment,
            hintStyle: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.grey50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.widthPct(12)),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        SizedBox(height: context.heightPct(16)),
        TripPrimaryButton(
          label: l10n.tripSubmitRating,
          busy: state.actionInFlight,
          onPressed: state.actionInFlight
              ? null
              : () => context.read<TripTrackingCubit>().rate(
                    rating: _rating,
                    comment: _commentController.text.trim().isEmpty
                        ? null
                        : _commentController.text.trim(),
                  ),
        ),
      ],
    );
  }
}
