import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/location_service.dart';
import '../../trip/data/repos/maps_repo.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final MapsRepo _mapsRepo;

  HomeCubit(this._mapsRepo) : super(HomeInitial()) {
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
      emit(const HomeLoaded(currentLocation: 'Location Error'));
    }
    // Fire-and-forget: saved Home/Work load independently of GPS so a slow
    // fix doesn't delay showing the saved-address tiles.
    unawaited(loadSavedLocations());
  }

  /// Loads the rider's saved Home/Work addresses from the backend so the
  /// Where-To sheet's tiles have real, usable coordinates.
  Future<void> loadSavedLocations() async {
    try {
      final saved = await _mapsRepo.getSavedLocations();
      _update(
        savedHomeAddress: saved['home']?.address,
        savedHomeCoords: saved['home']?.coordinates,
        savedWorkAddress: saved['work']?.address,
        savedWorkCoords: saved['work']?.coordinates,
      );
    } catch (_) {
      // Non-fatal — the rider can still use the app without saved addresses.
    }
  }

  HomeLoaded? get _loaded => state is HomeLoaded ? state as HomeLoaded : null;

  void _update({
    Object? pickupAddress = _keep,
    Object? pickupCoords = _keep,
    Object? selectedDestination = _keep,
    Object? selectedDestinationCoords = _keep,
    Object? savedHomeAddress = _keep,
    Object? savedHomeCoords = _keep,
    Object? savedWorkAddress = _keep,
    Object? savedWorkCoords = _keep,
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
      savedHomeAddress: savedHomeAddress == _keep
          ? s.savedHomeAddress
          : savedHomeAddress as String?,
      savedHomeCoords: savedHomeCoords == _keep
          ? s.savedHomeCoords
          : savedHomeCoords as LatLng?,
      savedWorkAddress: savedWorkAddress == _keep
          ? s.savedWorkAddress
          : savedWorkAddress as String?,
      savedWorkCoords: savedWorkCoords == _keep
          ? s.savedWorkCoords
          : savedWorkCoords as LatLng?,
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

  /// Saves the rider's Home address (locally + persisted to the backend) so
  /// re-selecting it later carries real coordinates, not just a label.
  Future<void> saveHomeAddress({
    required String address,
    required LatLng coords,
  }) async {
    _update(savedHomeAddress: address, savedHomeCoords: coords);
    await _mapsRepo.upsertSavedLocation(
      label: 'home',
      address: address,
      coordinates: coords,
    );
  }

  /// Saves the rider's Work address the same way.
  Future<void> saveWorkAddress({
    required String address,
    required LatLng coords,
  }) async {
    _update(savedWorkAddress: address, savedWorkCoords: coords);
    await _mapsRepo.upsertSavedLocation(
      label: 'work',
      address: address,
      coordinates: coords,
    );
  }
}

/// Sentinel so [HomeCubit._update] can distinguish "keep" from "set to null".
const Object _keep = Object();
