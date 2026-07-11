import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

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
  final String? savedHomeAddress;
  final LatLng? savedHomeCoords;
  final String? savedWorkAddress;
  final LatLng? savedWorkCoords;

  const HomeLoaded({
    this.currentLocation,
    this.currentLocationCoords,
    this.pickupAddress,
    this.pickupCoords,
    this.selectedDestination,
    this.selectedDestinationCoords,
    this.savedHomeAddress,
    this.savedHomeCoords,
    this.savedWorkAddress,
    this.savedWorkCoords,
  });

  /// The coordinates sent as the trip origin: custom pickup, else current GPS.
  LatLng? get originCoords => pickupCoords ?? currentLocationCoords;

  /// Label shown in the pickup field.
  String get pickupLabel =>
      pickupAddress ?? currentLocation ?? 'Current Location';

  @override
  List<Object?> get props => [
    currentLocation,
    currentLocationCoords,
    pickupAddress,
    pickupCoords,
    selectedDestination,
    selectedDestinationCoords,
    savedHomeAddress,
    savedHomeCoords,
    savedWorkAddress,
    savedWorkCoords,
  ];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
