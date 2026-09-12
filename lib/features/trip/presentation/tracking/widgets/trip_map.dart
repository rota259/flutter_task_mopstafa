import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/map_tile_config.dart';
import '../trip_tracking_state.dart';

/// The live map: route polyline plus pickup / destination / driver markers.
class TripMap extends StatelessWidget {
  final MapController mapController;
  final TripTrackingState state;
  const TripMap({super.key, required this.mapController, required this.state});

  List<LatLng> _routeLine() {
    final route = state.trip?.routePoints ?? const <LatLng>[];
    if (route.isNotEmpty) return route;
    return [
      if (state.trip?.origin != null) state.trip!.origin!.latLng,
      if (state.trip?.destination != null) state.trip!.destination!.latLng,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final origin = state.trip?.origin?.latLng;
    final dest = state.trip?.destination?.latLng;
    final driverLoc = state.driverLocation;
    final center = origin ?? dest ?? const LatLng(30.0444, 31.2357);
    final line = _routeLine();

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: AppConstants.initialMapZoom,
        minZoom: AppConstants.minZoom,
        maxZoom: AppConstants.maxZoom,
      ),
      children: [
        TileLayer(
          urlTemplate: MapTileConfig.tileUrlTemplate,
          subdomains: MapTileConfig.subdomains,
          tileSize: MapTileConfig.tileSize,
          zoomOffset: MapTileConfig.zoomOffset,
          userAgentPackageName: MapTileConfig.userAgentPackageName,
        ),
        if (line.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: line,
                strokeWidth: 6,
                color: AppColors.primary,
                borderStrokeWidth: 2.5,
                borderColor: Colors.white.withValues(alpha: 0.95),
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (origin != null) _dotMarker(origin, AppColors.primary),
            if (dest != null) _pinMarker(dest, AppColors.darkRed),
            if (driverLoc != null) _driverMarker(driverLoc),
          ],
        ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              MapTileConfig.osmAttribution,
              onTap: () => launchUrlString(MapTileConfig.osmAttributionUrl),
            ),
          ],
        ),
      ],
    );
  }

  /// Pickup: a filled dot with a white ring, centred on the coordinate.
  Marker _dotMarker(LatLng point, Color color) => Marker(
        point: point,
        width: 26,
        height: 26,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
        ),
      );

  /// Destination: a teardrop pin whose tip (bottom-centre) sits on the point.
  Marker _pinMarker(LatLng point, Color color) => Marker(
        point: point,
        width: 40,
        height: 48,
        alignment: Alignment.bottomCenter,
        child: Icon(Icons.location_on, color: color, size: 44),
      );

  /// Driver: a clean vehicle badge with a shadow so it reads as the car.
  Marker _driverMarker(LatLng point) => Marker(
        point: point,
        width: 40,
        height: 40,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
            ],
          ),
          child: const Icon(Icons.local_taxi_rounded, color: Colors.white, size: 22),
        ),
      );
}
