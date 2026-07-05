class AppConstants {
  static const searchDebounce = Duration(milliseconds: 400);
  static const routeRefreshInterval = Duration(seconds: 10);
  static const routeRetryDelay = Duration(seconds: 5);
  static const initialMapZoom = 15.0;
  static const minZoom = 5.0;
  static const maxZoom = 18.0;
  // Same tiles as the home/map feature (MapConstants.googleTileUrl) so every
  // map in the app looks identical.
  static const osmTileUrl =
      'https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';
  static const tileSubdomains = ['mt0', 'mt1', 'mt2', 'mt3'];
  static const tileUserAgentPackageName = 'com.za2zo2a.app';
  static const searchResultLimit = 10;
  static const nominatimCountryCode = 'eg';
  static const tabletBreakpoint = 900.0;
  static const homeMapHeightFactor = 0.45;
  static const rideMapHeightFactor = 0.5;
  static const mapAnimationDuration = Duration(milliseconds: 450);
}
