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
import '../../../core/services/location_service.dart';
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
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.55,
      ),
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(child: child),
      ),
    );
  }

  Widget _riderRow(BuildContext context, DriverTripState state) => Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Icon(Icons.person, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              state.trip?.riderName ?? 'Rider',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (state.trip?.riderPhone != null &&
              state.trip!.riderPhone!.isNotEmpty)
            IconButton(
              onPressed: () => _callRider(state.trip!.riderPhone),
              icon: Icon(Icons.phone, color: AppColors.primary),
              tooltip: 'Call ${state.trip!.riderPhone}',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
        ],
      );

  Widget _cancelButton(BuildContext context) => TextButton.icon(
        onPressed: () => _openCancelReasons(context),
        icon: Icon(Icons.close, size: 18, color: AppColors.error),
        label: Text('Cancel trip',
            style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
      );

  Widget _headingPanel(BuildContext context, DriverTripState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Head to pickup',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _riderRow(context, state),
        const SizedBox(height: 8),
        if (state.trip?.origin?.address != null)
          Row(
            children: [
              Icon(Icons.my_location, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(child: Text(state.trip!.origin!.address!)),
            ],
          ),
        if (state.trip?.fare != null) ...[
          const SizedBox(height: 12),
          _FareBreakdown(trip: state.trip!),
        ],
        const SizedBox(height: 16),
        // Navigate to pickup via Google Maps
        if (state.trip?.origin != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.navigation_outlined),
            label: const Text('Navigate to Pickup',
                style: TextStyle(fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () =>
                _navigateTo(state.trip!.origin!.lat, state.trip!.origin!.lng),
          ),
        const SizedBox(height: 12),
        if (!state.arrived) ...[
          if (state.isNearPickup)
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: state.actionInFlight
                  ? null
                  : () => context.read<DriverTripCubit>().markArrived(),
              child: state.actionInFlight
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Arrived at pickup'),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Get within ${kArrivalGeofenceMeters.toStringAsFixed(0)}m of '
                'the pickup point to confirm arrival',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
        ] else ...[
          _WaitTimer(state: state),
          const SizedBox(height: 12),
          _pinEntry(context, state),
        ],
        const SizedBox(height: 8),
        Center(child: _cancelButton(context)),
      ],
    );
  }

  Widget _pinEntry(BuildContext context, DriverTripState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text("Enter the rider's 4-digit PIN to start"),
        const SizedBox(height: 10),
        TextField(
          controller: _pinController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, letterSpacing: 12),
          decoration: InputDecoration(
            counterText: '',
            errorText: state.pinError,
            border: const OutlineInputBorder(),
            hintText: '••••',
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: state.actionInFlight
              ? null
              : () {
                  final pin = _pinController.text.trim();
                  if (pin.length == 4) {
                    context.read<DriverTripCubit>().startTrip(pin);
                  }
                },
          child: state.actionInFlight
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Start Trip'),
        ),
      ],
    );
  }

  Widget _inProgressPanel(BuildContext context, DriverTripState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Trip in progress',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (state.trip?.destination?.address != null)
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: AppColors.darkRed),
              const SizedBox(width: 6),
              Expanded(child: Text(state.trip!.destination!.address!)),
            ],
          ),
        const SizedBox(height: 12),
        if (state.trip?.destination != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.navigation_outlined),
            label: const Text('Navigate to Destination',
                style: TextStyle(fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _navigateTo(
                state.trip!.destination!.lat, state.trip!.destination!.lng),
          ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: state.actionInFlight
              ? null
              : () => context.read<DriverTripCubit>().complete(),
          child: state.actionInFlight
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Complete trip'),
        ),
      ],
    );
  }

  Widget _completedPanel(BuildContext context, DriverTripState state) {
    if (state.rated) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 44),
          const SizedBox(height: 10),
          const Text('Thanks for your feedback!'),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go('/driver/home'),
              child: const Text('Done'),
            ),
          ),
        ],
      );
    }
    final fare = state.trip?.fare;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 40),
        const SizedBox(height: 8),
        Text('Trip completed',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge),
        if (fare != null) ...[
          const SizedBox(height: 6),
          Center(
            child: Text('You earned EGP ${fare.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 10),
          _FareBreakdown(trip: state.trip!),
        ],
        const SizedBox(height: 16),
        const Text('Rate your rider'),
        const SizedBox(height: 8),
        Center(
          child: RatingBar.builder(
            initialRating: _rating.toDouble(),
            minRating: 1,
            allowHalfRating: false,
            itemCount: 5,
            itemBuilder: (context, _) =>
                const Icon(Icons.star, color: Colors.amber),
            onRatingUpdate: (v) => _rating = v.toInt(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _commentController,
          decoration: const InputDecoration(
            hintText: 'Add a comment (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: state.actionInFlight
              ? null
              : () => context.read<DriverTripCubit>().rate(
                    rating: _rating,
                    comment: _commentController.text.trim().isEmpty
                        ? null
                        : _commentController.text.trim(),
                  ),
          child: state.actionInFlight
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Submit rating'),
        ),
      ],
    );
  }

  Widget _cancelledPanel(BuildContext context, DriverTripState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.info_outline, color: AppColors.darkRed, size: 40),
        const SizedBox(height: 10),
        Text(
          state.status == TripStatus.cancelled
              ? 'This trip was cancelled'
              : 'Trip ended',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (state.trip?.cancelReason != null) ...[
          const SizedBox(height: 6),
          Text('Reason: ${state.trip!.cancelReason}',
              textAlign: TextAlign.center),
        ],
        if (state.compensationPaid != null) ...[
          const SizedBox(height: 10),
          Text(
            'You earned EGP ${state.compensationPaid!.toStringAsFixed(0)} '
            'no-show compensation',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.go('/driver/home'),
          child: const Text('Back to dispatch'),
        ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fareRow('Base price', basePrice),
          if (pickupSurcharge > 0) ...[
            const SizedBox(height: 4),
            _fareRow('Pickup surcharge', pickupSurcharge),
          ],
          const Divider(height: 16),
          _fareRow('Total', total, bold: true),
        ],
      ),
    );
  }

  Widget _fareRow(String label, double value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 14 : 12,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? AppColors.textPrimary : AppColors.textSecondary,
    );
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: freeToCancel
            ? AppColors.error.withValues(alpha: 0.08)
            : AppColors.grey100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text('Waiting for rider',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            _format(elapsed),
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            freeToCancel
                ? "You can now cancel for free — you'll earn "
                    '${kNoShowCompensationEgp.toStringAsFixed(0)} EGP compensation.'
                : "If the rider doesn't show, you can cancel free of charge "
                    'after 3 minutes.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: freeToCancel ? AppColors.error : AppColors.textSecondary,
              fontWeight: freeToCancel ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
