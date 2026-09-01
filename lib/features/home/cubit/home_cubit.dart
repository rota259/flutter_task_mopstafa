import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/services/location_service.dart';
import '../../trip/data/repos/maps_repo.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final MapsRepo _mapsRepo;
  final LocalCache _cache;

  static const _savedLocationsCacheKey = 'saved_locations';

  HomeCubit(this._mapsRepo, this._cache) : super(HomeInitial()) {
    _loadInitialData();
  }

  void _loadInitialData() async {
    emit(HomeLoading());
    try {
      final position = await LocationService.getCurrentLocation();
      emit(
        HomeLoaded(
          currentLocation: 'Current Location',
          currentLocationCoords: LatLng(position.latitude, position.longitude),
        ),
      );
    } catch (e) {
      // Location unavailable (denied, GPS off, or timed out). Fall back to a
      // sensible default (Cairo centre) with real coordinates so the map and
      // trip request still work instead of leaving the app stuck.
      emit(
        const HomeLoaded(
          currentLocation: 'Cairo',
          currentLocationCoords: LatLng(30.0444, 31.2357),
        ),
      );
    }
    // Fire-and-forget: saved Home/Work load independently of GPS so a slow
    // fix doesn't delay showing the saved-address tiles.
    unawaited(loadSavedLocations());
  }

  /// Loads the rider's saved locations with a stale-while-revalidate pattern:
  /// show the cached list instantly, then refresh from the backend and update.
  Future<void> loadSavedLocations() async {
    // 1) Instant: last-known saved locations from the (per-user) local cache.
    //    Emit the cached list even when empty — on a fresh login this clears any
    //    previous account's in-memory list so a new user never sees stale data.
    final cached = _cache
        .readList(_savedLocationsCacheKey)
        .map(SavedLocation.fromJson)
        .whereType<SavedLocation>()
        .toList();
    _update(savedLocations: cached);

    // 2) Revalidate: authoritative list from the backend, then persist it.
    try {
      final saved = await _mapsRepo.getSavedLocations();
      _update(savedLocations: saved);
      await _cacheSaved(saved);
    } catch (_) {
      // Non-fatal — keep showing cached addresses if the refresh fails.
    }
  }

  Future<void> _cacheSaved(List<SavedLocation> list) =>
      _cache.write(_savedLocationsCacheKey, list.map((e) => e.toJson()).toList());

  HomeLoaded? get _loaded => state is HomeLoaded ? state as HomeLoaded : null;

  void _update({
    Object? pickupAddress = _keep,
    Object? pickupCoords = _keep,
    Object? selectedDestination = _keep,
    Object? selectedDestinationCoords = _keep,
    Object? savedLocations = _keep,
  }) {
    final s = _loaded;
    if (s == null) return;
    emit(HomeLoaded(
      currentLocation: s.currentLocation,
      currentLocationCoords: s.currentLocationCoords,
      pickupAddress: pickupAddress == _keep
          ? s.pickupAddress
          : pickupAddress as String?,
      pickupCoords:
          pickupCoords == _keep ? s.pickupCoords : pickupCoords as LatLng?,
      selectedDestination: selectedDestination == _keep
          ? s.selectedDestination
          : selectedDestination as String?,
      selectedDestinationCoords: selectedDestinationCoords == _keep
          ? s.selectedDestinationCoords
          : selectedDestinationCoords as LatLng?,
      savedLocations: savedLocations == _keep
          ? s.savedLocations
          : savedLocations as List<SavedLocation>,
    ));
  }

  void selectDestination(String? destination, {LatLng? coords}) {
    _update(
      selectedDestination: destination,
      selectedDestinationCoords: coords,
    );
  }

  /// Clear the destination inline (rider can re-pick without leaving).
  void clearDestination() => _update(
        selectedDestination: null,
        selectedDestinationCoords: null,
      );

  /// Set a custom pickup (e.g. tapped on the map + reverse-geocoded).
  void setPickup(LatLng coords, String address) =>
      _update(pickupAddress: address, pickupCoords: coords);

  /// Clear the custom pickup → reverts to current GPS.
  void clearPickup() => _update(pickupAddress: null, pickupCoords: null);

  /// Create-or-update a saved location by [label] (e.g. 'home', 'work', or a
  /// custom label like 'gym'). Persists to the backend and refreshes state
  /// from the authoritative list it returns. Throws [ApiError] on failure so
  /// the UI can surface it.
  Future<void> saveLocation({
    required String label,
    required String address,
    required LatLng coords,
  }) async {
    final updated = await _mapsRepo.upsertSavedLocation(
      label: label.trim(),
      address: address,
      coordinates: coords,
    );
    _update(savedLocations: updated);
    await _cacheSaved(updated);
  }

  /// Deletes a saved location by label and refreshes state from the returned
  /// list. Throws [ApiError] on failure.
  Future<void> deleteLocation(String label) async {
    final updated = await _mapsRepo.deleteSavedLocation(label);
    _update(savedLocations: updated);
    await _cacheSaved(updated);
  }

  // Kept for the existing Set-Home / Set-Work search flows.
  Future<void> saveHomeAddress({
    required String address,
    required LatLng coords,
  }) =>
      saveLocation(label: 'home', address: address, coords: coords);

  Future<void> saveWorkAddress({
    required String address,
    required LatLng coords,
  }) =>
      saveLocation(label: 'work', address: address, coords: coords);
}

/// Sentinel so [HomeCubit._update] can distinguish "keep" from "set to null".
const Object _keep = Object();
