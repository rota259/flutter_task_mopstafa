import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/pressable_scale.dart';
import '../../../../../core/widgets/trip_bottom_sheet.dart';
import '../../../../../l10n/app_localizations.dart';
import '../trip_tracking_cubit.dart';

/// Confirmation sheet for cancelling an active trip. On confirm it fires a
/// haptic and asks the cubit to cancel with the rider-cancel reason.
Future<void> confirmCancelTrip(BuildContext context) async {
  final cubit = context.read<TripTrackingCubit>();
  final l10n = AppLocalizations.of(context);
  final reason = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => TripBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: EdgeInsets.all(ctx.widthPct(14)),
              decoration: BoxDecoration(
                color: AppColors.darkRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.report_gmailerrorred_rounded,
                  color: AppColors.darkRed, size: ctx.widthPct(30)),
            ),
          ),
          SizedBox(height: ctx.heightPct(14)),
          Text(l10n.tripCancelTripQ,
              textAlign: TextAlign.center, style: AppTextStyles.h3(ctx)),
          SizedBox(height: ctx.heightPct(8)),
          Text(
            l10n.tripCancelConfirmBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(ctx)
                .copyWith(color: AppColors.textSecondary),
          ),
          SizedBox(height: ctx.heightPct(20)),
          PressableScale(
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkRed,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: ctx.heightPct(15)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ctx.widthPct(50)),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx, 'Cancelled by rider'),
                child: Text(l10n.tripYesCancel,
                    style: AppTextStyles.button(ctx)
                        .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          SizedBox(height: ctx.heightPct(10)),
          PressableScale(
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: ctx.heightPct(15)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.tripNoKeepIt,
                    style: AppTextStyles.button(ctx)
                        .copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  if (reason != null) {
    HapticFeedback.mediumImpact();
    cubit.cancel(reason: reason);
  }
}
