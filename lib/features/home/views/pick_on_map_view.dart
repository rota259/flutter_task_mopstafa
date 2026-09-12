import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/map_tile_config.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/responsive.dart';
import '../../../l10n/app_localizations.dart';

class PickOnMapView extends StatefulWidget {
  const PickOnMapView({super.key});

  @override
  State<PickOnMapView> createState() => _PickOnMapViewState();
}

class _PickOnMapViewState extends State<PickOnMapView> {
  final _mapController = MapController();
  LatLng _center = const LatLng(30.0444, 31.2357); // Cairo default
  LatLng? _picked;

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  Future<void> _loadCurrentLocation() async {
    try {
      final pos = await LocationService.getCurrentLocation();
      if (!mounted) return;
      final here = LatLng(pos.latitude, pos.longitude);
      setState(() => _center = here);
      _mapController.move(here, AppConstants.initialMapZoom);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pickDestinationTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: AppConstants.initialMapZoom,
              minZoom: AppConstants.minZoom,
              maxZoom: AppConstants.maxZoom,
              onTap: (tapPos, point) {
                setState(() => _picked = point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: MapTileConfig.tileUrlTemplate,
                subdomains: MapTileConfig.subdomains,
                tileSize: MapTileConfig.tileSize,
                zoomOffset: MapTileConfig.zoomOffset,
                userAgentPackageName: MapTileConfig.userAgentPackageName,
              ),
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _picked!,
                      width: 44,
                      height: 48,
                      alignment: Alignment.bottomCenter,
                      child: Icon(Icons.location_on,
                          color: AppColors.primary, size: 44),
                    ),
                  ],
                ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    MapTileConfig.osmAttribution,
                    onTap: () =>
                        launchUrlString(MapTileConfig.osmAttributionUrl),
                  ),
                ],
              ),
            ],
          ),
          // Center crosshair hint (before pick)
          if (_picked == null)
            const Center(
              child: Icon(Icons.add, size: 32, color: Colors.black38),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.widthPct(16)),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.widthPct(12))),
            ),
            onPressed: _picked != null ? () => context.pop(_picked) : null,
            child: Text(
              _picked != null ? l10n.pickConfirmLocation : l10n.pickTapToPick,
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: context.fontPct(16)),
            ),
          ),
        ),
      ),
    );
  }
}
