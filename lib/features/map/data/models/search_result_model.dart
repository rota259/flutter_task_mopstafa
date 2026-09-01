import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class SearchResultModel extends Equatable {
  final String displayName;
  final double lat;
  final double lon;
  final String placeId;

  /// Primary label (POI/business name when TomTom returns one, else the first
  /// address segment). Kept explicit so we don't have to re-derive it by
  /// splitting [displayName] on a comma, which duplicated the name into the
  /// subtitle for POI results.
  final String? primaryText;

  /// Secondary label (the full street address), shown under [title].
  final String? secondaryText;

  /// Straight-line distance from the rider, in metres, when a user location
  /// was known at search time. Used to show "1.2 km" context in the list.
  final double? distanceMeters;

  const SearchResultModel({
    required this.displayName,
    required this.lat,
    required this.lon,
    required this.placeId,
    this.primaryText,
    this.secondaryText,
    this.distanceMeters,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    return SearchResultModel(
      displayName: (json['display_name'] ?? '') as String,
      lat: double.tryParse('${json['lat'] ?? ''}') ?? 0,
      lon: double.tryParse('${json['lon'] ?? ''}') ?? 0,
      placeId: '${json['place_id'] ?? ''}',
    );
  }

  SearchResultModel copyWith({double? distanceMeters}) => SearchResultModel(
        displayName: displayName,
        lat: lat,
        lon: lon,
        placeId: placeId,
        primaryText: primaryText,
        secondaryText: secondaryText,
        distanceMeters: distanceMeters ?? this.distanceMeters,
      );

  LatLng get coordinates => LatLng(lat, lon);

  String get title {
    if (primaryText != null && primaryText!.trim().isNotEmpty) {
      return primaryText!.trim();
    }
    final separatorIndex = displayName.indexOf(',');
    if (separatorIndex == -1) {
      return displayName.trim();
    }

    return displayName.substring(0, separatorIndex).trim();
  }

  String get address {
    if (secondaryText != null && secondaryText!.trim().isNotEmpty) {
      return secondaryText!.trim();
    }
    final separatorIndex = displayName.indexOf(',');
    if (separatorIndex == -1) {
      return displayName.trim();
    }

    return displayName.substring(separatorIndex + 1).trim();
  }

  /// Human-friendly distance ("650 m" / "3.4 km"), or null when unknown.
  String? get distanceLabel {
    final meters = distanceMeters;
    if (meters == null) return null;
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(meters >= 10000 ? 0 : 1)} km';
  }

  @override
  List<Object?> get props =>
      [displayName, lat, lon, placeId, primaryText, secondaryText, distanceMeters];
}
