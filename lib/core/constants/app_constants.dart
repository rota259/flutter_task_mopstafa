import 'map_tile_config.dart';

class AppConstants {
  static const searchDebounce = Duration(milliseconds: 400);
  static const routeRefreshInterval = Duration(seconds: 10);
  static const routeRetryDelay = Duration(seconds: 5);
  static const initialMapZoom = 15.0;
  static const minZoom = 5.0;
  static const maxZoom = 18.0;
  // Raster OSM tiles. Rider and driver maps now share the same OSM source
  // (single definition in MapTileConfig.tileUrlTemplate).
  static const osmTileUrl = MapTileConfig.tileUrlTemplate;
  static const tileSubdomains = MapTileConfig.subdomains;
  static const tileUserAgentPackageName = 'com.za2zo2a.app';
  static const tileSize = MapTileConfig.tileSize;
  static const tileZoomOffset = MapTileConfig.zoomOffset;
  static const searchResultLimit = 10;
  static const nominatimCountryCode = 'eg';
  static const tabletBreakpoint = 900.0;
  static const homeMapHeightFactor = 0.45;
  static const rideMapHeightFactor = 0.5;
  static const mapAnimationDuration = Duration(milliseconds: 450);
}
