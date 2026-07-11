import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/map_tile_config.dart';
import '../../../../../core/services/map_style_provider.dart';
import '../../../map_constants.dart';
import '../../viewmodel/map_state.dart';
import 'map_marker_icon.dart';

/// Renders the live map: MapTiler vector tiles, route polyline, user/
/// destination markers.
///
/// This widget is rebuilt on every GPS tick (the user marker legitimately
/// needs to move), but the polyline and destination marker are cached and
/// only rebuilt when their underlying data actually changes — otherwise
/// [Element.updateChild]'s identical-widget short-circuit lets Flutter skip
/// re-diffing/repainting them on ticks where only the user location moved.
class MapCanvas extends StatefulWidget {
  final MapLocationLoaded state;
  final MapController mapController;
  final VoidCallback onMapTap;
  final void Function(MapCamera camera, bool hasGesture) onPositionChanged;

  const MapCanvas({
    super.key,
    required this.state,
    required this.mapController,
    required this.onMapTap,
    required this.onPositionChanged,
  });

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  List<LatLng>? _cachedRoutePoints;
  Widget? _cachedPolylineLayer;

  LatLng? _cachedDestination;
  Widget? _cachedDestinationMarker;

  late final Future<Style> _styleFuture;

  @override
  void initState() {
    super.initState();
    _styleFuture = MapStyleProvider.load();
  }

  Widget _buildPolylineLayer(List<LatLng> routePoints) {
    if (_cachedPolylineLayer != null &&
        listEquals(_cachedRoutePoints, routePoints)) {
      return _cachedPolylineLayer!;
    }
    _cachedRoutePoints = routePoints;
    return _cachedPolylineLayer = RepaintBoundary(
      child: PolylineLayer(
        polylines: [
          Polyline(
            points: routePoints,
            strokeWidth: 5,
            color: AppColors.info,
            borderStrokeWidth: 3,
            borderColor: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationMarker(LatLng destination) {
    if (_cachedDestinationMarker != null && _cachedDestination == destination) {
      return _cachedDestinationMarker!;
    }
    _cachedDestination = destination;
    return _cachedDestinationMarker = MarkerLayer(
      key: const ValueKey('destination-marker-layer'),
      markers: [
        Marker(
          key: const ValueKey('destination-marker'),
          point: destination,
          width: 56,
          height: 72,
          child: const IgnorePointer(child: MapDestinationMarker()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return FutureBuilder<Style>(
      future: _styleFuture,
      builder: (context, snapshot) {
        final style = snapshot.data;
        return FlutterMap(
          mapController: widget.mapController,
          options: MapOptions(
            initialCenter: state.userLocation,
            initialZoom: MapConstants.initialZoom,
            minZoom: MapConstants.minZoom,
            maxZoom: MapConstants.maxZoom,
            onTap: (tapPosition, point) => widget.onMapTap(),
            onPositionChanged: widget.onPositionChanged,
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
            if (state.routePoints.isNotEmpty)
              _buildPolylineLayer(state.routePoints),
            // User marker: recreated every tick by design — it needs to move.
            MarkerLayer(
              key: const ValueKey('user-marker-layer'),
              markers: [
                Marker(
                  key: const ValueKey('user-marker'),
                  point: state.userLocation,
                  width: 70,
                  height: 70,
                  child: const IgnorePointer(child: MapUserLocationMarker()),
                ),
              ],
            ),
            if (state.destination != null)
              _buildDestinationMarker(state.destination!),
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
}
