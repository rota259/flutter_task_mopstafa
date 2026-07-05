import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';
import '../models/trip_model.dart';

/// Trip history (rider & driver) — GET /api/trips/history?page=&limit=
class TripsRepo with RepositoryBase {
  final DioClient _dioClient;

  TripsRepo(this._dioClient);

  Future<List<TripModel>> getTripHistory({int page = 1, int limit = 10}) {
    return guard(() async {
      final res = await _dioClient.dio.get(
        ApiEndpoints.tripHistory,
        queryParameters: {'page': page, 'limit': limit},
      );
      return _asList(res.data).map(TripModel.fromJson).toList();
    });
  }

  /// GET /api/trips/:id — full details for the trip-details screen (populates
  /// rider + driver).
  Future<TripModel> getTripById(String id) {
    return guard(() async {
      final res = await _dioClient.dio.get(ApiEndpoints.trip(id));
      return TripModel.fromJson(_asMap(res.data));
    });
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};

  /// The history envelope is { success, message, data: { trips: [...],
  /// pagination } }, so we must unwrap `data` and THEN drill into `trips`.
  /// (The previous version stopped at `data` — a Map, not a List — and silently
  /// returned an empty list, which is why history always looked empty.)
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
