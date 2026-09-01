import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../chat/views/open_chat.dart';
import '../trip_tracking_cubit.dart';
import '../trip_tracking_state.dart';

/// Full-width filled action button used across the trip panels.
class TripPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  const TripPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      enabled: onPressed != null,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.grey300,
            elevation: 0,
            padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
          ),
          onPressed: onPressed,
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.2, color: Colors.white))
              : Text(label,
                  style: AppTextStyles.button(context)
                      .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

/// Full-width outlined action button used across the trip panels.
class TripOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const TripOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      enabled: onPressed != null,
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(color: AppColors.grey300),
            padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
          ),
          onPressed: onPressed,
          child: Text(label,
              style: AppTextStyles.button(context)
                  .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

/// Chat entry point — available once a driver is matched.
class TripChatButton extends StatelessWidget {
  final TripTrackingState state;
  const TripChatButton({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.driver == null) return const SizedBox.shrink();
    final tripId = context.read<TripTrackingCubit>().tripId;
    return IconButton(
      tooltip: 'Chat',
      icon: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary),
      onPressed: () => openTripChat(
        context,
        tripId: tripId,
        otherName: state.driver?.name ?? AppLocalizations.of(context).tripDriver,
      ),
    );
  }
}
