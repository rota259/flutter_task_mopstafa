import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';

class LiveShareStartResult {
  final String token;
  final String shareUrl;

  const LiveShareStartResult({required this.token, required this.shareUrl});

  factory LiveShareStartResult.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.mapField(['data']) ?? rawJson;
    return LiveShareStartResult(
      token: map.str(['token']) ?? '',
      shareUrl: map.str(['shareUrl']) ?? '',
    );
  }
}

/// Live location sharing — a rider starts a session, periodically pushes
/// their coordinates while it's active, and can stop it manually. The public
/// tracking page (no auth) is served by the backend at `{shareUrl}`; this
/// repo only drives the authenticated rider-side calls.
class LiveShareRepo with RepositoryBase {
  final DioClient _client;

  LiveShareRepo(this._client);

  Future<LiveShareStartResult> start() {
    return guard(() async {
      final res = await _client.dio.post(ApiEndpoints.liveShareStart);
      return LiveShareStartResult.fromJson(_asMap(res.data));
    });
  }

  Future<void> updateLocation({
    required String token,
    required double lat,
    required double lng,
  }) {
    return guard(() async {
      await _client.dio.patch(
        ApiEndpoints.liveShareLocation(token),
        data: {'lat': lat, 'lng': lng},
      );
    });
  }

  Future<void> stop(String token) {
    return guard(() async {
      await _client.dio.post(ApiEndpoints.liveShareStop(token));
    });
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
}
