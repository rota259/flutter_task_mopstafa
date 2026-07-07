import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';
import '../models/trip_models.dart';

/// Rider + shared trip endpoints (/api/trips/*). All real HTTP.
class TripRepo with RepositoryBase {
  final DioClient _client;

  TripRepo(this._client);

  /// Rider requests a trip → POST /api/trips/request
  ///
  /// Backend expects each endpoint nested as:
  ///   { origin: { coordinates: {lat,lng}, address }, destination: {...} }
  Future<TripModel> requestTrip({
    required GeoPoint origin,
    required GeoPoint destination,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.requestTrip,
        data: {
          'origin': _endpointJson(origin),
          'destination': _endpointJson(destination),
        },
      );
      return TripModel.fromJson(_asMap(res.data));
    });
  }

  Map<String, dynamic> _endpointJson(GeoPoint p) => {
    'coordinates': {'lat': p.lat, 'lng': p.lng},
    if (p.address != null) 'address': p.address,
  };

  /// GET /api/trips/:id — used by the tracking poller.
  Future<TripModel> getTrip(String id) {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.trip(id));
      return TripModel.fromJson(_asMap(res.data));
    });
  }

  /// GET /api/trips/active — returns the user's current non-completed trip,
  /// or null if none exists.
  Future<TripModel?> getActiveTrip() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.activeTrip);
      final map = _asMap(res.data);
      final data = map['data'];
      if (data == null) return null;
      if (data is Map) return TripModel.fromJson(Map<String, dynamic>.from(data));
      return null;
    });
  }

  /// POST /api/trips/:id/cancel { reason, reasonCode }
  ///
  /// [reasonCode] categorizes the cancellation (e.g. "rider_no_show",
  /// "wrong_pickup"). For "rider_no_show" the backend independently enforces
  /// the 3-minute-since-arrival wait using its own `arrivedAt` timestamp — a
  /// premature attempt is rejected with a 400 explaining how long is left.
  /// Returns the compensation amount (EGP) when the backend paid one out.
  Future<double?> cancelTrip(
    String id, {
    required String reason,
    String? reasonCode,
  }) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.cancelTrip(id),
        data: {
          'reason': reason,
          'reasonCode': ?reasonCode,
        },
      );
      final map = _asMap(res.data);
      final data = map.mapField(['data']) ?? map;
      return data.dbl(['compensation']);
    });
  }

  /// POST /api/trips/:id/rate  (rider or driver). Backend reads `review`;
  /// `comment` is sent too for tolerance.
  Future<void> rateTrip(String id, {required int rating, String? comment}) {
    return guard(() async {
      await _client.dio.post(
        ApiEndpoints.rateTrip(id),
        data: {
          'rating': rating,
          if (comment != null && comment.isNotEmpty) ...{
            'review': comment,
            'comment': comment,
          },
        },
      );
    });
  }

  /// GET /api/trips/history?page=&limit=
  Future<List<TripModel>> history({int page = 1, int limit = 10}) {
    return guard(() async {
      final res = await _client.dio.get(
        ApiEndpoints.tripHistory,
        queryParameters: {'page': page, 'limit': limit},
      );
      return _asList(res.data).map(TripModel.fromJson).toList();
    });
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};

  /// History may be a bare list, or wrapped as { data: { trips: [...] } }.
  /// Unwrap `data` first, then drill into the list key so we don't stop at the
  /// envelope object (which is a Map, not a List).
  List<Map<String, dynamic>> _asList(dynamic data) {
    dynamic list = data;
    if (data is Map) {
      final inner = data['data'] ?? data;
      if (inner is List) {
        list = inner;
      } else if (inner is Map) {
        list = inner['trips'] ??
            inner['results'] ??
            inner['items'] ??
            inner['docs'] ??
            data['trips'] ??
            data['results'] ??
            data['items'] ??
            const [];
      } else {
        list = const [];
      }
    }
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
