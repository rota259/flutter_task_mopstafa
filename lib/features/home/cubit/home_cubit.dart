import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/location_service.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial()) {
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
  }

  HomeLoaded? get _loaded => state is HomeLoaded ? state as HomeLoaded : null;

  void _update({
    Object? pickupAddress = _keep,
    Object? pickupCoords = _keep,
    Object? selectedDestination = _keep,
    Object? selectedDestinationCoords = _keep,
    Object? savedHomeAddress = _keep,
    Object? savedWorkAddress = _keep,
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
      savedWorkAddress: savedWorkAddress == _keep
          ? s.savedWorkAddress
          : savedWorkAddress as String?,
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

  void saveHomeAddress(String address) =>
      _update(savedHomeAddress: address);

  void saveWorkAddress(String address) =>
      _update(savedWorkAddress: address);
}

/// Sentinel so [HomeCubit._update] can distinguish "keep" from "set to null".
const Object _keep = Object();
