import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../../trip/data/repos/maps_repo.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final String? currentLocation;
  final LatLng? currentLocationCoords;

  /// Custom pickup chosen on the map (null → defaults to current GPS).
  final String? pickupAddress;
  final LatLng? pickupCoords;

  final String? selectedDestination;
  final LatLng? selectedDestinationCoords;

  /// All saved locations (Home, Work, and custom labels), keyed by unique
  /// label on the backend.
  final List<SavedLocation> savedLocations;

  const HomeLoaded({
    this.currentLocation,
    this.currentLocationCoords,
    this.pickupAddress,
    this.pickupCoords,
    this.selectedDestination,
    this.selectedDestinationCoords,
    this.savedLocations = const [],
  });

  /// The coordinates sent as the trip origin: custom pickup, else current GPS.
  LatLng? get originCoords => pickupCoords ?? currentLocationCoords;

  /// Label shown in the pickup field.
  String get pickupLabel =>
      pickupAddress ?? currentLocation ?? 'Current Location';

  /// Look up a saved location by (case-insensitive) label.
  SavedLocation? savedByLabel(String label) {
    for (final loc in savedLocations) {
      if (loc.label.toLowerCase() == label.toLowerCase()) return loc;
    }
    return null;
  }

  // Convenience accessors kept so existing Home/Work UI keeps working.
  String? get savedHomeAddress => savedByLabel('home')?.address;
  LatLng? get savedHomeCoords => savedByLabel('home')?.coordinates;
  String? get savedWorkAddress => savedByLabel('work')?.address;
  LatLng? get savedWorkCoords => savedByLabel('work')?.coordinates;

  @override
  List<Object?> get props => [
    currentLocation,
    currentLocationCoords,
    pickupAddress,
    pickupCoords,
    selectedDestination,
    selectedDestinationCoords,
    savedLocations,
  ];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
