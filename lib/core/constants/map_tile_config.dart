import 'api_keys.dart';

/// Single source of truth for map tile providers used across the app.
///
/// Rider maps (map_canvas.dart, pick_on_map_view.dart,
/// trip_tracking_screen.dart) render TomTom's pre-rendered RASTER map
/// tiles — plain `TileLayer`, same pattern as the OSM/MapTiler raster tiles
/// tried before. TomTom was chosen over MapTiler/OSM-based providers because
/// its search index has proprietary, non-OSM POI/business data (malls,
/// brands, chains) — the exact gap that caused "Mall of Egypt" and similar
/// branded venues to not show up in search.
///
/// [tileUrlTemplate]/[subdomains] are kept only because the driver's
/// active-trip map (`driver_trip_screen.dart`, out of scope — driver side is
/// not touched) still depends on them via `AppConstants.osmTileUrl`.
class MapTileConfig {
  const MapTileConfig._();

  // ── OSM raster (driver's active-trip map only — do not remove) ────────
  static const String tileUrlTemplate =
      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const List<String> subdomains = ['a', 'b', 'c'];

  // ── TomTom raster map tiles (rider maps) ───────────────────────────────
  // layer=basic, style=main, 256px tiles (flutter_map's TileLayer default),
  // per TomTom Map Display API v1: /map/1/tile/{layer}/{style}/{z}/{x}/{y}.png
  static const String tomTomRasterTileUrl =
      'https://api.tomtom.com/map/1/tile/basic/main/{z}/{x}/{y}.png'
      '?key=${ApiKeys.tomTomApiKey}';

  static const String userAgentPackageName = 'com.za2zo2a.app';

  // TomTom's terms require visible attribution; kept alongside OpenStreetMap
  // credit since TomTom's own map data is itself partly OSM-derived.
  static const String tomTomAttribution = '© TomTom';
  static const String tomTomAttributionUrl =
      'https://www.tomtom.com/legal/en_gb/product-attributions/';
  static const String osmAttribution = '© OpenStreetMap contributors';
  static const String osmAttributionUrl = 'https://www.openstreetmap.org/copyright';
}
