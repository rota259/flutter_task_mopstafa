/// Single source of truth for the map tiles used across the app.
///
/// All maps (rider: map_canvas.dart, pick_on_map_view.dart,
/// trip_tracking_screen.dart; driver: driver_trip_screen.dart via
/// `AppConstants.osmTileUrl`) render OpenStreetMap raster tiles through a plain
/// `TileLayer`.
///
/// NOTE — this is the ONE place the tile source lives. Swapping to a dedicated
/// provider later (MapTiler, a self-hosted/proxied server, etc.) is a one-line
/// change to [tileUrlTemplate] + [subdomains].
///
/// OSM has no official dark basemap, so the same light tiles are used in both
/// light and dark mode (the app's dark theme still applies to all the map
/// chrome — markers, sheets, controls).
///
/// Search is unaffected: it stays on the backend-proxied TomTom Fuzzy Search
/// (chosen for Egypt POI coverage) — only the visible basemap is OSM.
class MapTileConfig {
  const MapTileConfig._();

  // ── OSM raster tiles (all maps) ────────────────────────────────────────
  static const String tileUrlTemplate =
      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const List<String> subdomains = ['a', 'b', 'c'];

  // OSM's tile usage policy requires a valid identifying User-Agent.
  static const String userAgentPackageName = 'com.za2zo2a.app';

  // OSM requires visible attribution.
  static const String osmAttribution = '© OpenStreetMap contributors';
  static const String osmAttributionUrl =
      'https://www.openstreetmap.org/copyright';
}
