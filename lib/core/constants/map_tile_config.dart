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

  // ── MapTiler raster tiles (all maps) ───────────────────────────────────
  // A dedicated CDN provider — far faster and more reliable than the free
  // public OSM tile server (which is rate-limited for apps). This is a
  // client-side key, meant to ship in the app; restrict it by allowed
  // origins/referrers in the MapTiler dashboard for production.
  static const String _mapTilerKey = 'T4oBnni1McnvXuu0fdx1';

  // `streets-v2` raster PNG tiles. MapTiler serves from a single host (no
  // `{s}` subdomains), so `subdomains` is intentionally empty.
  static const String tileUrlTemplate =
      'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=$_mapTilerKey';
  static const List<String> subdomains = <String>[];

  // MapTiler serves 512×512 tiles. flutter_map assumes 256px tiles by default,
  // so render at 512 with a -1 zoom offset to keep zoom levels aligned (a plain
  // 256 assumption would make everything look one level too close and blurry).
  static const double tileSize = 512;
  static const double zoomOffset = -1;

  // A valid identifying User-Agent is good practice for any tile provider.
  static const String userAgentPackageName = 'com.za2zo2a.app';

  // MapTiler's TOS requires visible attribution for MapTiler + OpenStreetMap.
  static const String osmAttribution =
      '© MapTiler © OpenStreetMap contributors';
  static const String osmAttributionUrl = 'https://www.maptiler.com/copyright/';
}
