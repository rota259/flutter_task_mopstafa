import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import 'package:url_launcher/url_launcher_string.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/map_tile_config.dart';
import '../../../../core/services/map_style_provider.dart';
import '../../data/models/trip_models.dart';
import 'trip_tracking_cubit.dart';
import 'trip_tracking_state.dart';

/// Single live trip-tracking screen. One map + one status-driven bottom card.
/// Sections switch by trip status; polling is paused while backgrounded.
class TripTrackingScreen extends StatefulWidget {
  const TripTrackingScreen({super.key});

  @override
  State<TripTrackingScreen> createState() => _TripTrackingScreenState();
}

class _TripTrackingScreenState extends State<TripTrackingScreen>
    with WidgetsBindingObserver {
  final _mapController = MapController();
  final _commentController = TextEditingController();
  int _rating = 5;
  String? _lastFitKey;
  late final Future<Style> _styleFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _styleFuture = MapStyleProvider.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _commentController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<TripTrackingCubit>();
    if (state == AppLifecycleState.resumed) {
      cubit.resume();
    } else {
      cubit.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TripTrackingCubit, TripTrackingState>(
        builder: (context, state) {
          if (state.loadingInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          _fitCamera(state);
          return Stack(
            children: [
              _buildMap(state),
              if (state.error != null) _errorBanner(state.error!),
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildPanel(context, state),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Map ────────────────────────────────────────────────────────────────
  List<LatLng> _routeLine(TripTrackingState s) {
    final route = s.trip?.routePoints ?? const <LatLng>[];
    if (route.isNotEmpty) return route;
    return [
      if (s.trip?.origin != null) s.trip!.origin!.latLng,
      if (s.trip?.destination != null) s.trip!.destination!.latLng,
    ];
  }

  /// Fit the map to show pickup, destination and (if present) the driver.
  void _fitCamera(TripTrackingState s) {
    final pts = <LatLng>[
      if (s.trip?.origin != null) s.trip!.origin!.latLng,
      if (s.trip?.destination != null) s.trip!.destination!.latLng,
      if (s.driverLocation != null) s.driverLocation!,
    ];
    if (pts.isEmpty) return;
    final key = pts
        .map((p) => '${p.latitude.toStringAsFixed(4)},'
            '${p.longitude.toStringAsFixed(4)}')
        .join('|');
    if (key == _lastFitKey) return;
    _lastFitKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        if (pts.length == 1) {
          _mapController.move(pts.first, AppConstants.initialMapZoom);
        } else {
          _mapController.fitCamera(
            CameraFit.bounds(
              bounds: LatLngBounds.fromPoints(pts),
              padding: const EdgeInsets.fromLTRB(60, 80, 60, 320),
            ),
          );
        }
      } catch (_) {}
    });
  }

  Widget _buildMap(TripTrackingState state) {
    final origin = state.trip?.origin?.latLng;
    final dest = state.trip?.destination?.latLng;
    final driverLoc = state.driverLocation;
    final center = origin ?? dest ?? const LatLng(30.0444, 31.2357);
    final line = _routeLine(state);

    return FutureBuilder<Style>(
      future: _styleFuture,
      builder: (context, snapshot) {
        final style = snapshot.data;
        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: AppConstants.initialMapZoom,
            minZoom: AppConstants.minZoom,
            maxZoom: AppConstants.maxZoom,
          ),
          children: [
            if (style != null)
              VectorTileLayer(
                tileProviders: style.providers,
                theme: style.theme,
                sprites: style.sprites,
                layerMode: VectorTileLayerMode.vector,
              )
            else
              ColoredBox(color: AppColors.grey100),
            if (line.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                      points: line, strokeWidth: 4, color: AppColors.primary),
                ],
              ),
            MarkerLayer(
              markers: [
                if (origin != null)
                  _marker(origin, Icons.my_location, AppColors.primary),
                if (dest != null)
                  _marker(dest, Icons.location_on, AppColors.darkRed),
                if (driverLoc != null)
                  _marker(driverLoc, Icons.local_taxi, AppColors.secondary),
              ],
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  MapTileConfig.mapTilerAttribution,
                  onTap: () =>
                      launchUrlString(MapTileConfig.mapTilerAttributionUrl),
                ),
                TextSourceAttribution(
                  MapTileConfig.osmAttribution,
                  onTap: () => launchUrlString(MapTileConfig.osmAttributionUrl),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Marker _marker(LatLng point, IconData icon, Color color) => Marker(
        point: point,
        width: 46,
        height: 46,
        child: Icon(icon, color: color, size: 38),
      );

  // ── Status panel ─────────────────────────────────────────────────────────
  Widget _buildPanel(BuildContext context, TripTrackingState state) {
    final child = switch (state.status) {
      TripStatus.requested => _requestedPanel(context, state),
      TripStatus.accepted => _acceptedPanel(context, state),
      TripStatus.inProgress => _inProgressPanel(context, state),
      TripStatus.completed => _completedPanel(context, state),
      TripStatus.cancelled => _cancelledPanel(context, state),
      TripStatus.unknown => _requestedPanel(context, state),
    };

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.5,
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

  // Shared trip summary: pickup, destination, fare.
  Widget _tripSummary(BuildContext context, TripTrackingState state) {
    final t = state.trip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _addrRow(Icons.my_location, AppColors.primary,
            t?.origin?.address ?? 'Pickup'),
        const SizedBox(height: 8),
        _addrRow(Icons.location_on, AppColors.darkRed,
            t?.destination?.address ?? 'Destination'),
        if (t?.fare != null) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Fare', style: Theme.of(context).textTheme.bodyMedium),
              Text('EGP ${t!.fare!.toStringAsFixed(2)}',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _addrRow(IconData icon, Color color, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis)),
        ],
      );

  Widget _requestedPanel(BuildContext context, TripTrackingState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tripSummary(context, state),
        const Divider(height: 24),
        if (state.searchTimedOut) ...[
          const Icon(Icons.search_off, size: 36, color: AppColors.darkRed),
          const SizedBox(height: 8),
          Text('No drivers found nearby',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: state.actionInFlight
                      ? null
                      : () => _confirmCancel(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.actionInFlight
                      ? null
                      : () => context.read<TripTrackingCubit>().retry(),
                  child: const Text('Keep searching'),
                ),
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text('Looking for a driver…',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed:
                state.actionInFlight ? null : () => _confirmCancel(context),
            child: const Text('Cancel request'),
          ),
        ],
      ],
    );
  }

  Widget _acceptedPanel(BuildContext context, TripTrackingState state) {
    final driver = state.driver;
    final pin = state.trip?.pin;
    final eta = state.etaMinutes;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Driver on the way',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            if (eta != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                // ETA is an estimate (driver→pickup distance), not backend ETA.
                child: Text('~$eta min',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Icon(Icons.person, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(driver?.name ?? 'Your driver',
                      style: Theme.of(context).textTheme.titleMedium),
                  if (driver != null && driver.vehicleLabel.isNotEmpty)
                    Text(driver.vehicleLabel,
                        style: Theme.of(context).textTheme.bodySmall),
                  if (driver?.plate != null && driver!.plate!.isNotEmpty)
                    Text('Plate: ${driver.plate}',
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (driver?.rating != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  Text(driver!.rating!.toStringAsFixed(1)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (pin != null && pin.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                const Text('Share this PIN with your driver'),
                const SizedBox(height: 6),
                Text(
                  pin,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed:
              state.actionInFlight ? null : () => _confirmCancel(context),
          child: const Text('Cancel trip'),
        ),
      ],
    );
  }

  Widget _inProgressPanel(BuildContext context, TripTrackingState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.navigation, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text('On the way to your destination',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _addrRow(Icons.location_on, AppColors.darkRed,
            state.trip?.destination?.address ?? 'Destination'),
      ],
    );
  }

  Widget _completedPanel(BuildContext context, TripTrackingState state) {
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
              onPressed: () => context.go('/home'),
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
        Text('Trip completed', style: Theme.of(context).textTheme.titleLarge),
        if (fare != null) ...[
          const SizedBox(height: 8),
          Text('Fare: EGP ${fare.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium),
        ],
        const SizedBox(height: 16),
        const Text('Rate your driver'),
        const SizedBox(height: 8),
        Center(
          child: RatingBar.builder(
            initialRating: _rating.toDouble(),
            minRating: 1,
            allowHalfRating: false,
            itemCount: 5,
            itemBuilder: (context, index) =>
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
          onPressed: state.actionInFlight
              ? null
              : () => context.read<TripTrackingCubit>().rate(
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

  Widget _cancelledPanel(BuildContext context, TripTrackingState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.cancel, color: AppColors.darkRed, size: 40),
        const SizedBox(height: 10),
        Text('Trip cancelled',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium),
        if (state.trip?.cancelReason != null) ...[
          const SizedBox(height: 6),
          Text('Reason: ${state.trip!.cancelReason}',
              textAlign: TextAlign.center),
        ],
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.go('/home'),
          child: const Text('Back to home'),
        ),
      ],
    );
  }

  Widget _errorBanner(String message) => Positioned(
        top: MediaQuery.of(context).padding.top + 8,
        left: 12,
        right: 12,
        child: Material(
          color: AppColors.darkRed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.wifi_off, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(message,
                      style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> _confirmCancel(BuildContext context) async {
    final cubit = context.read<TripTrackingCubit>();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel trip?'),
        content: const Text('Are you sure you want to cancel this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('No, keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'Cancelled by rider'),
            child: const Text('Yes, cancel'),
          ),
        ],
      ),
    );
    if (reason != null) {
      cubit.cancel(reason: reason);
    }
  }
}
