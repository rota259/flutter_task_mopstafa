import 'package:latlong2/latlong.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';

/// Place/address/POI search — proxied through the backend's TomTom Fuzzy
/// Search endpoint (`/api/map/search-places`) so the API key never reaches
/// the client. TomTom's proprietary POI/business data (malls, brand chains)
/// covers cases OSM-based providers miss. Results carry real coordinates
/// directly — no separate "details" round trip needed.
class PlacesRepo with RepositoryBase {
  final DioClient _client;

  PlacesRepo(this._client);

  Future<List<PlaceSuggestion>> search(String query, {LatLng? near}) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.searchPlaces,
        data: {
          'query': query,
          if (near != null)
            'near': {'lat': near.latitude, 'lng': near.longitude},
        },
      );
      final map = _asMap(res.data);
      final body = map.mapField(['data']) ?? map;
      final list = body['results'];
      if (list is! List) return const <PlaceSuggestion>[];
      return list
          .whereType<Map>()
          .map((e) => PlaceSuggestion.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    });
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
}

class PlaceSuggestion {
  final String text;
  final String placeName;
  final double lat;
  final double lng;

  const PlaceSuggestion({
    required this.text,
    required this.placeName,
    required this.lat,
    required this.lng,
  });

  LatLng get coordinates => LatLng(lat, lng);

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestion(
      text: json.str(['text']) ?? '',
      placeName: json.str(['placeName']) ?? '',
      lat: json.dbl(['lat']) ?? 0,
      lng: json.dbl(['lng']) ?? 0,
    );
  }
}
