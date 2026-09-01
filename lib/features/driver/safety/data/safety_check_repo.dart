import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/repository_base.dart';

/// An active chat-safety identity demand for the driver: they must submit an
/// identity selfie for [tripId] before [secondsRemaining] hits zero.
class SafetyDemand {
  final String tripId;
  final int secondsRemaining;

  const SafetyDemand({required this.tripId, required this.secondsRemaining});
}

/// Driver identity / chat-safety selfie endpoints. The photo is uploaded to
/// Cloudinary client-side (same pattern as documents); only the URL is posted.
class SafetyCheckRepo with RepositoryBase {
  final DioClient _client;

  SafetyCheckRepo(this._client);

  /// Returns the active safety demand, or null if none is pending. Also used
  /// as the driver-app poll to detect a newly-raised flag.
  Future<SafetyDemand?> checkSafetyDemand() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverSelfieStatus);
      final body = _data(res.data);
      final safety = body.mapField(['safetyCheck']);
      if (safety == null || safety['required'] != true) return null;
      final tripId = safety.str(['tripId']);
      if (tripId == null || tripId.isEmpty) return null;
      return SafetyDemand(
        tripId: tripId,
        secondsRemaining: safety.integer(['secondsRemaining']) ?? 0,
      );
    });
  }

  /// Submit the identity selfie for a flagged trip.
  Future<void> submitSafetySelfie({
    required String tripId,
    required String photoUrl,
  }) {
    return guard(() async {
      await _client.dio.post(
        ApiEndpoints.driverSelfieCheck,
        data: {'photoUrl': photoUrl, 'tripId': tripId},
      );
    });
  }

  Map<String, dynamic> _data(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      return map.mapField(['data']) ?? map;
    }
    return <String, dynamic>{};
  }
}
