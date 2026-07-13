import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../trip/data/models/trip_models.dart';
import 'driver_trip_cubit.dart';
import 'driver_trip_state.dart';

class _CancelReason {
  final String code;
  final String label;
  const _CancelReason(this.code, this.label);
}

const _reasons = <_CancelReason>[
  _CancelReason('rider_no_show', "Rider isn't here"),
  _CancelReason('wrong_pickup', 'Wrong pickup location'),
  _CancelReason('rider_requested', 'Rider asked to cancel'),
  _CancelReason('too_many_riders', 'Too many riders'),
  _CancelReason('rider_not_responding', 'Rider not responding'),
  _CancelReason('car_issue', 'Car issue'),
  _CancelReason('other', 'Other'),
];

/// Uber-style cancellation reason picker for the driver's active trip.
/// Pushed via a plain Navigator route so it inherits the same
/// [DriverTripCubit] instance already provided to the trip screen.
class DriverCancelReasonView extends StatefulWidget {
  const DriverCancelReasonView({super.key});

  @override
  State<DriverCancelReasonView> createState() =>
      _DriverCancelReasonViewState();
}

class _DriverCancelReasonViewState extends State<DriverCancelReasonView> {
  String? _selectedCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cancel trip'),
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: BlocConsumer<DriverTripCubit, DriverTripState>(
        listenWhen: (prev, curr) =>
            prev.status != curr.status || prev.cancelError != curr.cancelError,
        listener: (context, state) {
          if (state.status == TripStatus.cancelled) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final selected = _selectedCode;
          final isNoShow = selected == 'rider_no_show';
          final canFreeCancel = state.canCancelNoShowFree;
          final waitBlocked = isNoShow && state.arrived && !canFreeCancel;

          return Column(
            children: [
              Expanded(
                child: RadioGroup<String>(
                  groupValue: _selectedCode,
                  onChanged: (v) => setState(() => _selectedCode = v),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reasons.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final r = _reasons[i];
                      final isSelected = _selectedCode == r.code;
                      return RadioListTile<String>(
                        value: r.code,
                        activeColor: AppColors.primary,
                        title: Text(r.label,
                            style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal)),
                        subtitle: r.code == 'rider_no_show' && state.arrived
                            ? Text(
                                canFreeCancel
                                    ? 'Free cancel — you\'ll earn '
                                        '${kNoShowCompensationEgp.toStringAsFixed(0)} EGP compensation.'
                                    : 'Wait until 3 minutes pass since arrival to '
                                        'cancel for free and earn '
                                        '${kNoShowCompensationEgp.toStringAsFixed(0)} EGP.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: canFreeCancel
                                      ? Colors.green.shade700
                                      : AppColors.textSecondary,
                                ),
                              )
                            : null,
                      );
                    },
                  ),
                ),
              ),
              if (state.cancelError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Text(
                    state.cancelError!,
                    style: TextStyle(color: AppColors.error, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: PressableScale(
                  enabled: !(selected == null || state.actionInFlight),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        disabledBackgroundColor: AppColors.grey300,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50)),
                      ),
                      onPressed: selected == null || state.actionInFlight
                          ? null
                          : () {
                              if (waitBlocked) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(SnackBar(
                                    content: Text(
                                      "Wait until 3 minutes pass — if the rider "
                                      "doesn't show, cancel and you'll earn "
                                      "${kNoShowCompensationEgp.toStringAsFixed(0)} EGP compensation.",
                                    ),
                                  ));
                                return;
                              }
                              context.read<DriverTripCubit>().cancel(
                                    reasonCode: selected,
                                    reasonText: _reasons
                                        .firstWhere((r) => r.code == selected)
                                        .label,
                                  );
                            },
                      child: state.actionInFlight
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Confirm cancellation',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
