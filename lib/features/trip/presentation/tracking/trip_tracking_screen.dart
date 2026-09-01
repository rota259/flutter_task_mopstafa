import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import 'trip_tracking_cubit.dart';
import 'trip_tracking_state.dart';
import 'widgets/trip_map.dart';
import 'widgets/trip_status_panel.dart';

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
  String? _lastFitKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
              TripMap(mapController: _mapController, state: state),
              if (state.error != null) _errorBanner(state.error!),
              Align(
                alignment: Alignment.bottomCenter,
                child: TripStatusPanel(state: state),
              ),
            ],
          );
        },
      ),
    );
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
}
