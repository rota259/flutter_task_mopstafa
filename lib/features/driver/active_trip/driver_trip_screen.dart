import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/animated_fare_text.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../chat/views/open_chat.dart';
import '../../../core/widgets/trip_bottom_sheet.dart';
import '../../trip/data/models/trip_models.dart';
import 'driver_cancel_reason_view.dart';
import 'driver_trip_cubit.dart';
import 'driver_trip_state.dart';

class DriverTripScreen extends StatefulWidget {
  const DriverTripScreen({super.key});

  @override
  State<DriverTripScreen> createState() => _DriverTripScreenState();
}

class _DriverTripScreenState extends State<DriverTripScreen>
    with WidgetsBindingObserver {
  final _mapController = MapController();
  final _pinController = TextEditingController();
  final _commentController = TextEditingController();
  int _rating = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  /// Open external navigation to [lat],[lng]. Requests location permission
  /// first (best-effort) so navigation has GPS, then tries, in order, the
  /// Google Maps turn-by-turn intent, a generic geo: intent, and finally the
  /// Maps web URL. Launching directly (instead of gating on canLaunchUrl, which
  /// is unreliable on Android 11+) and falling through the list makes this work
  /// whether or not the Maps app is installed.
  Future<void> _navigateTo(double lat, double lng) async {
    try {
      await LocationService.getCurrentLocation();
    } catch (_) {
      // permission denied/unavailable — still open maps
    }
    final candidates = <Uri>[
      Uri.parse('google.navigation:q=$lat,$lng&mode=d'),
      Uri.parse('geo:$lat,$lng?q=$lat,$lng'),
      Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
    ];
    for (final uri in candidates) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {
        // Scheme not handled on this device — try the next candidate.
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Could not open maps for navigation')),
      );
  }

  Future<void> _callRider(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      await launchUrl(uri);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Could not open the dialer')));
    }
  }

  void _openCancelReasons(BuildContext context) {
    final cubit = context.read<DriverTripCubit>();
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const DriverCancelReasonView(),
      ),
    ));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<DriverTripCubit>();
    if (state == AppLifecycleState.resumed) {
      cubit.resume();
    } else {
      cubit.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<DriverTripCubit, DriverTripState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return Stack(
            children: [
              _buildMap(state),
              Align(
                alignment: Alignment.bottomCenter,
                child: _panel(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMap(DriverTripState state) {
    final pickup = state.trip?.origin?.latLng;
    final dest = state.trip?.destination?.latLng;
    final driver = state.driverLocation;
    final center = driver ?? pickup ?? const LatLng(30.0444, 31.2357);

    final markers = <Marker>[
      if (driver != null)
        _marker(driver, Icons.local_taxi, AppColors.secondary),
      if (pickup != null) _marker(pickup, Icons.my_location, AppColors.primary),
      if (dest != null) _marker(dest, Icons.location_on, AppColors.darkRed),
    ];

    // While heading: driver→pickup route; in-progress: pickup→dest.
    final line = state.headingRoute.isNotEmpty &&
            state.status == TripStatus.accepted
        ? state.headingRoute
        : (state.trip?.routePoints.isNotEmpty ?? false)
            ? state.trip!.routePoints
            : [?pickup, ?dest];

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: AppConstants.initialMapZoom,
        minZoom: AppConstants.minZoom,
        maxZoom: AppConstants.maxZoom,
      ),
      children: [
        TileLayer(
          urlTemplate: AppConstants.osmTileUrl,
          subdomains: AppConstants.tileSubdomains,
          tileSize: AppConstants.tileSize,
          zoomOffset: AppConstants.tileZoomOffset,
          userAgentPackageName: AppConstants.tileUserAgentPackageName,
        ),
        if (line.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(points: line, strokeWidth: 4, color: AppColors.primary),
            ],
          ),
        MarkerLayer(markers: markers),
      ],
    );
  }

  Marker _marker(LatLng p, IconData icon, Color color) => Marker(
        point: p,
        width: 44,
        height: 44,
        child: Icon(icon, color: color, size: 34),
      );

  Widget _panel(BuildContext context, DriverTripState state) {
    final child = switch (state.status) {
      TripStatus.accepted => _headingPanel(context, state),
      TripStatus.inProgress => _inProgressPanel(context, state),
      TripStatus.completed => _completedPanel(context, state),
      TripStatus.cancelled => _cancelledPanel(context, state),
      _ => _cancelledPanel(context, state),
    };
    // Cap the sheet to the space actually available above the keyboard. When
    // the number pad opens for the PIN, the viewport shrinks — without this the
    // sheet keeps its full-height 60% cap and overflows ("broken sizes"); with
    // it, the sheet fits and its SingleChildScrollView scrolls instead.
    final mq = MediaQuery.of(context);
    final available = mq.size.height - mq.viewInsets.bottom - mq.padding.top;
    final sixty = mq.size.height * 0.6;
    final maxHeight = available * 0.9 < sixty ? available * 0.9 : sixty;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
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
            child: KeyedSubtree(key: ValueKey(state.status), child: child),
          ),
        ),
      ),
    );
  }

  Widget _riderRow(BuildContext context, DriverTripState state) => Row(
        children: [
          CircleAvatar(
            radius: context.widthPct(24),
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Icon(Icons.person, color: AppColors.primary),
          ),
          SizedBox(width: context.widthPct(12)),
          Expanded(
            child: Text(
              state.trip?.riderName ?? 'Rider',
              style: AppTextStyles.bodyLarge(context).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          PressableScale(
            onTap: () => openTripChat(
              context,
              tripId: context.read<DriverTripCubit>().tripId,
              otherName: state.trip?.riderName ?? 'Rider',
            ),
            child: Container(
              padding: EdgeInsets.all(context.widthPct(10)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chat_bubble_outline_rounded,
                  color: AppColors.primary, size: context.widthPct(20)),
            ),
          ),
          SizedBox(width: context.widthPct(8)),
          if (state.trip?.riderPhone != null &&
              state.trip!.riderPhone!.isNotEmpty)
            PressableScale(
              onTap: () => _callRider(state.trip!.riderPhone),
              child: Container(
                padding: EdgeInsets.all(context.widthPct(10)),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.phone, color: AppColors.primary, size: context.widthPct(20)),
              ),
            ),
        ],
      );

  Widget _cancelButton(BuildContext context) => PressableScale(
        onTap: () => _openCancelReasons(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.close_rounded, size: context.widthPct(18), color: AppColors.error),
            SizedBox(width: context.widthPct(4)),
            Text('Cancel trip',
                style: AppTextStyles.bodyMedium(context)
                    .copyWith(color: AppColors.error, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  Widget _navigateButton(BuildContext context, String label, VoidCallback onPressed) {
    return PressableScale(
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: Icon(Icons.navigation_outlined, size: context.widthPct(18)),
          label: Text(label, style: AppTextStyles.button(context)
              .copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: BorderSide(color: AppColors.primary),
            padding: EdgeInsets.symmetric(vertical: context.heightPct(14)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.widthPct(50))),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }

  Widget _primaryButton(
    BuildContext context, {
    required String label,
    required VoidCallback? onPressed,
    bool busy = false,
  }) {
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
                borderRadius: BorderRadius.circular(context.widthPct(50))),
          ),
          onPressed: onPressed,
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(label,
                  style: AppTextStyles.button(context)
                      .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _headingPanel(BuildContext context, DriverTripState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Head to pickup', style: AppTextStyles.h3(context)),
        SizedBox(height: context.heightPct(12)),
        _riderRow(context, state),
        SizedBox(height: context.heightPct(10)),
        if (state.trip?.origin?.address != null)
          Row(
            children: [
              Icon(Icons.my_location, size: context.widthPct(16), color: AppColors.primary),
              SizedBox(width: context.widthPct(6)),
              Expanded(
                child: Text(state.trip!.origin!.address!,
                    style: AppTextStyles.bodyMedium(context))),
            ],
          ),
        if (state.trip?.fare != null) ...[
          SizedBox(height: context.heightPct(12)),
          _FareBreakdown(trip: state.trip!),
        ],
        SizedBox(height: context.heightPct(16)),
        if (state.trip?.origin != null)
          _navigateButton(context, 'Navigate to Pickup',
              () => _navigateTo(state.trip!.origin!.lat, state.trip!.origin!.lng)),
        SizedBox(height: context.heightPct(12)),
        if (!state.arrived) ...[
          if (state.isNearPickup)
            _primaryButton(
              context,
              label: 'Arrived at pickup',
              busy: state.actionInFlight,
              onPressed: state.actionInFlight
                  ? null
                  : () => context.read<DriverTripCubit>().markArrived(),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(vertical: context.heightPct(12)),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(context.widthPct(14)),
              ),
              child: Text(
                'Get within ${kArrivalGeofenceMeters.toStringAsFixed(0)}m of '
                'the pickup point to confirm arrival',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
        ] else ...[
          _WaitTimer(state: state),
          SizedBox(height: context.heightPct(12)),
          _pinEntry(context, state),
        ],
        SizedBox(height: context.heightPct(8)),
        Center(child: _cancelButton(context)),
      ],
    );
  }

  Widget _pinEntry(BuildContext context, DriverTripState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Enter the rider's 4-digit PIN to start",
            style: AppTextStyles.bodyMedium(context)),
        SizedBox(height: context.heightPct(10)),
        TextField(
          controller: _pinController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.fontPct(26),
            letterSpacing: context.widthPct(10),
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            counterText: '',
            errorText: state.pinError,
            filled: true,
            fillColor: AppColors.grey50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.widthPct(14)),
              borderSide: BorderSide.none,
            ),
            hintText: '••••',
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        _primaryButton(
          context,
          label: 'Start Trip',
          busy: state.actionInFlight,
          onPressed: state.actionInFlight
              ? null
              : () {
                  final pin = _pinController.text.trim();
                  if (pin.length == 4) {
                    context.read<DriverTripCubit>().startTrip(pin);
                  }
                },
        ),
      ],
    );
  }

  Widget _inProgressPanel(BuildContext context, DriverTripState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Trip in progress', style: AppTextStyles.h3(context)),
        SizedBox(height: context.heightPct(8)),
        if (state.trip?.destination?.address != null)
          Row(
            children: [
              Icon(Icons.location_on, size: context.widthPct(16), color: AppColors.darkRed),
              SizedBox(width: context.widthPct(6)),
              Expanded(
                  child: Text(state.trip!.destination!.address!,
                      style: AppTextStyles.bodyMedium(context))),
            ],
          ),
        SizedBox(height: context.heightPct(12)),
        if (state.trip?.destination != null)
          _navigateButton(context, 'Navigate to Destination',
              () => _navigateTo(state.trip!.destination!.lat, state.trip!.destination!.lng)),
        SizedBox(height: context.heightPct(12)),
        _primaryButton(
          context,
          label: 'Complete trip',
          busy: state.actionInFlight,
          onPressed: state.actionInFlight
              ? null
              : () => context.read<DriverTripCubit>().complete(),
        ),
      ],
    );
  }

  Widget _completedPanel(BuildContext context, DriverTripState state) {
    if (state.rated) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success, size: context.widthPct(44)),
          SizedBox(height: context.heightPct(10)),
          Text('Thanks for your feedback!', style: AppTextStyles.h3(context)),
          SizedBox(height: context.heightPct(16)),
          _primaryButton(context,
              label: 'Done', onPressed: () => context.go('/driver/home')),
        ],
      );
    }
    final fare = state.trip?.fare;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: context.widthPct(40)),
        ),
        SizedBox(height: context.heightPct(8)),
        Text('Trip completed', textAlign: TextAlign.center, style: AppTextStyles.h3(context)),
        if (fare != null) ...[
          SizedBox(height: context.heightPct(6)),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('You earned ', style: AppTextStyles.bodyLarge(context)),
                AnimatedFareText(
                  value: fare,
                  style: TextStyle(
                    fontSize: context.fontPct(20),
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.heightPct(10)),
          _FareBreakdown(trip: state.trip!),
        ],
        SizedBox(height: context.heightPct(16)),
        Text('Rate your rider', style: AppTextStyles.bodyLarge(context)),
        SizedBox(height: context.heightPct(8)),
        Center(
          child: RatingBar.builder(
            initialRating: _rating.toDouble(),
            minRating: 1,
            allowHalfRating: false,
            itemCount: 5,
            itemBuilder: (context, _) => Icon(Icons.star_rounded, color: AppColors.warning),
            onRatingUpdate: (v) => _rating = v.toInt(),
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        TextField(
          controller: _commentController,
          style: AppTextStyles.bodyMedium(context),
          decoration: InputDecoration(
            hintText: 'Add a comment (optional)',
            hintStyle: AppTextStyles.bodyMedium(context).copyWith(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.grey50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.widthPct(12)),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        SizedBox(height: context.heightPct(14)),
        _primaryButton(
          context,
          label: 'Submit rating',
          busy: state.actionInFlight,
          onPressed: state.actionInFlight
              ? null
              : () => context.read<DriverTripCubit>().rate(
                    rating: _rating,
                    comment: _commentController.text.trim().isEmpty
                        ? null
                        : _commentController.text.trim(),
                  ),
        ),
      ],
    );
  }

  Widget _cancelledPanel(BuildContext context, DriverTripState state) {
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
            child: Icon(Icons.info_outline_rounded, color: AppColors.darkRed, size: context.widthPct(30)),
          ),
        ),
        SizedBox(height: context.heightPct(10)),
        Text(
          state.status == TripStatus.cancelled
              ? 'This trip was cancelled'
              : 'Trip ended',
          textAlign: TextAlign.center,
          style: AppTextStyles.h3(context),
        ),
        if (state.trip?.cancelReason != null) ...[
          SizedBox(height: context.heightPct(6)),
          Text('Reason: ${state.trip!.cancelReason}',
              textAlign: TextAlign.center, style: AppTextStyles.bodyMedium(context)),
        ],
        if (state.compensationPaid != null) ...[
          SizedBox(height: context.heightPct(10)),
          Text(
            'You earned EGP ${state.compensationPaid!.toStringAsFixed(0)} '
            'no-show compensation',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
          ),
        ],
        SizedBox(height: context.heightPct(16)),
        _primaryButton(context,
            label: 'Back to dispatch', onPressed: () => context.go('/driver/home')),
      ],
    );
  }
}

/// Fare breakdown (base price + pickup-distance surcharge = total), shown to
/// the driver so a pickup-surcharge line isn't a mystery. The surcharge is
/// only known once a driver — and their location — has been attached to the
/// trip, so it may be absent/zero before acceptance.
class _FareBreakdown extends StatelessWidget {
  final TripModel trip;

  const _FareBreakdown({required this.trip});

  @override
  Widget build(BuildContext context) {
    final total = trip.fare;
    if (total == null) return const SizedBox.shrink();
    final basePrice = trip.basePrice ?? total;
    final pickupSurcharge = trip.pickupSurcharge ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(14)),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fareRow(context, 'Base price', basePrice),
          if (pickupSurcharge > 0) ...[
            SizedBox(height: context.heightPct(4)),
            _fareRow(context, 'Pickup surcharge', pickupSurcharge),
          ],
          Divider(height: context.heightPct(18), color: AppColors.grey200),
          _fareRow(context, 'Total', total, bold: true),
        ],
      ),
    );
  }

  Widget _fareRow(BuildContext context, String label, double value, {bool bold = false}) {
    final style = bold
        ? AppTextStyles.bodyMedium(context).copyWith(fontWeight: FontWeight.w800)
        : AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('EGP ${value.toStringAsFixed(2)}', style: style),
      ],
    );
  }
}

/// Self-ticking "time since arrival" display. Owns its own 1s timer so only
/// this widget rebuilds. Turns red and swaps messaging once the driver has
/// waited long enough to cancel a no-show for free — mirrors, but does not
/// replace, the backend's own 3-minute enforcement.
class _WaitTimer extends StatefulWidget {
  final DriverTripState state;

  const _WaitTimer({required this.state});

  @override
  State<_WaitTimer> createState() => _WaitTimerState();
}

class _WaitTimerState extends State<_WaitTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = widget.state.waitElapsed ?? Duration.zero;
    final freeToCancel = widget.state.canCancelNoShowFree;
    final color = freeToCancel ? AppColors.error : AppColors.textPrimary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(14)),
      decoration: BoxDecoration(
        color: freeToCancel
            ? AppColors.error.withValues(alpha: 0.08)
            : AppColors.grey100,
        borderRadius: BorderRadius.circular(context.widthPct(14)),
      ),
      child: Column(
        children: [
          Text('Waiting for rider',
              style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary)),
          SizedBox(height: context.heightPct(4)),
          Text(
            _format(elapsed),
            style: TextStyle(
                fontSize: context.fontPct(28), fontWeight: FontWeight.w900, color: color),
          ),
          SizedBox(height: context.heightPct(4)),
          Text(
            freeToCancel
                ? "You can now cancel for free — you'll earn "
                    '${kNoShowCompensationEgp.toStringAsFixed(0)} EGP compensation.'
                : "If the rider doesn't show, you can cancel free of charge "
                    'after 3 minutes.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: freeToCancel ? AppColors.error : AppColors.textSecondary,
              fontWeight: freeToCancel ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
