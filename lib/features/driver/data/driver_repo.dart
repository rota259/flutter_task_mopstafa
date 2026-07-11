import 'package:latlong2/latlong.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/repository_base.dart';
import '../../auth/data/models/auth_model.dart';
import '../../trip/data/models/trip_models.dart';
import 'driver_models.dart';
import 'driver_public_info.dart';
import 'earnings_model.dart';

/// Result of POST /api/trips/:id/start — the backend tracks PIN attempts and
/// auto-cancels on the 3rd wrong attempt (all returned with HTTP 200).
class StartTripResult {
  final bool pinValid;
  final bool cancelled;
  final int? attemptsLeft;
  final String? message;
  final TripModel? trip;

  const StartTripResult({
    required this.pinValid,
    required this.cancelled,
    this.attemptsLeft,
    this.message,
    this.trip,
  });

  factory StartTripResult.fromResponse(Map<String, dynamic> root) {
    final data = root.mapField(['data']) ?? root;
    final tripMap = data.mapField(['trip']);
    // "Trip started" success has no pinValid flag but does carry the trip.
    final hasTrip = tripMap != null;
    final pinValid = data.boolean(['pinValid']) ??
        (hasTrip && tripMap.str(['status']) != 'cancelled');
    return StartTripResult(
      pinValid: pinValid,
      cancelled: data.boolean(['cancelled']) ?? false,
      attemptsLeft: data.integer(['attemptsLeft']),
      message: root.str(['message']),
      trip: hasTrip ? TripModel.fromJson(tripMap) : null,
    );
  }
}

/// Driver-side endpoints (/api/driver/* and the driver trip actions).
/// All real HTTP. No mocks.
class DriverRepo with RepositoryBase {
  final DioClient _client;

  DriverRepo(this._client);

  // ── Status / location ──────────────────────────────────────────────────
  Future<void> setAvailability(bool isAvailable) {
    return guard(() async {
      await _client.dio.patch(
        ApiEndpoints.driverStatus,
        data: {'isOnline': isAvailable},
      );
    });
  }

  Future<void> updateLocation(LatLng point) {
    return guard(() async {
      await _client.dio.patch(
        ApiEndpoints.driverLocation,
        data: {'lat': point.latitude, 'lng': point.longitude},
      );
    });
  }

  // ── Matching / trips ───────────────────────────────────────────────────
  /// GET /api/trips/available — open "requested" trips for this driver.
  Future<List<TripModel>> availableTrips() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.availableTrips);
      return _asList(res.data).map(TripModel.fromJson).toList();
    });
  }

  /// POST /api/trips/:id/accept — first to accept wins; a 4xx means taken.
  Future<TripModel> acceptTrip(String id) {
    return guard(() async {
      final res = await _client.dio.post(ApiEndpoints.acceptTrip(id));
      return TripModel.fromJson(_asMap(res.data));
    });
  }

  /// POST /api/trips/:id/arrived — driver confirms arrival at pickup. The
  /// backend stamps `arrivedAt` (source of truth for the 3-minute no-show
  /// wait) and notifies the rider.
  Future<TripModel> markArrived(String id) {
    return guard(() async {
      final res = await _client.dio.post(ApiEndpoints.arrivedTrip(id));
      return TripModel.fromJson(_asMap(res.data));
    });
  }

  /// POST /api/trips/:id/start { pin }
  ///
  /// The backend returns HTTP 200 even for a wrong PIN, with
  /// data: { pinValid, cancelled, attemptsLeft, trip? }. After 3 wrong
  /// attempts it auto-cancels the trip.
  Future<StartTripResult> startTrip(String id, {required String pin}) {
    return guard(() async {
      final res = await _client.dio.post(
        ApiEndpoints.startTrip(id),
        data: {'pin': pin},
      );
      return StartTripResult.fromResponse(_asMap(res.data));
    });
  }

  /// POST /api/trips/:id/complete
  Future<TripModel> completeTrip(String id) {
    return guard(() async {
      final res = await _client.dio.post(ApiEndpoints.completeTrip(id));
      return TripModel.fromJson(_asMap(res.data));
    });
  }

  // ── Profile / earnings ─────────────────────────────────────────────────
  Future<EarningsModel> earnings({String period = 'week'}) {
    return guard(() async {
      final res = await _client.dio.get(
        ApiEndpoints.driverEarnings,
        queryParameters: {'period': period},
      );
      return EarningsModel.fromJson(_asMap(res.data), period: period);
    });
  }

  // ── Stats / Balance / Bonus ─────────────────────────────────────────
  Future<DriverStatsModel> getStats() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverStats);
      return DriverStatsModel.fromJson(_asMap(res.data));
    });
  }

  Future<DriverBalanceModel> getBalance() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverBalance);
      return DriverBalanceModel.fromJson(_asMap(res.data));
    });
  }

  /// PATCH /api/driver/balance/recharge { amount, method } — driver tops up
  /// their own platform balance through Paymob (or the mock gateway in dev).
  /// `method` is recorded for bookkeeping only — Paymob's Unified Checkout
  /// page lets the driver pick card or wallet regardless. The real gateway
  /// always comes back `status: 'pending'` with a
  /// [RechargeInitiateResult.paymentUrl] to open in a webview; only the mock
  /// gateway ever returns `status: 'completed'` synchronously.
  Future<RechargeInitiateResult> rechargeBalance({
    required double amount,
    required String method,
  }) {
    return guard(() async {
      final res = await _client.dio.patch(
        ApiEndpoints.driverBalanceRecharge,
        data: {'amount': amount, 'method': method},
      );
      return RechargeInitiateResult.fromJson(_asMap(res.data));
    });
  }

  /// GET /api/driver/balance/recharge/:id/status — poll after the payment
  /// webview closes. The backend may also settle the transaction here as a
  /// dev-mode fallback (Paymob inquiry) when the real webhook can't reach a
  /// localhost backend.
  Future<RechargeStatusResult> getRechargeStatus(String transactionId) {
    return guard(() async {
      final res = await _client.dio.get(
        ApiEndpoints.driverBalanceRechargeStatus(transactionId),
      );
      return RechargeStatusResult.fromJson(_asMap(res.data));
    });
  }

  Future<DriverBonusModel> getBonus() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverBonus);
      return DriverBonusModel.fromJson(_asMap(res.data));
    });
  }

  // ── Wallet / Bank ─────────────────────────────────────────────────────
  Future<void> saveWallet(Map<String, dynamic> data) {
    return guard(() async {
      await _client.dio.patch(ApiEndpoints.driverWallet, data: data);
    });
  }

  Future<void> saveBank(Map<String, dynamic> data) {
    return guard(() async {
      await _client.dio.patch(ApiEndpoints.driverBank, data: data);
    });
  }

  /// PATCH /api/driver/payout-method { preferred: 'wallet'|'bank' } — choose
  /// which already-saved method payouts go to. Does not touch either
  /// method's saved data.
  Future<void> setPreferredPayoutMethod(String preferred) {
    return guard(() async {
      await _client.dio.patch(
        ApiEndpoints.driverPayoutMethod,
        data: {'preferred': preferred},
      );
    });
  }

  /// GET /api/driver/profile — the logged-in driver.
  Future<UserModel> myProfile() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverProfile);
      final map = _asMap(res.data);
      return UserModel.fromJson(
        map.mapField(['data', 'driver', 'profile', 'user']) ?? map,
      );
    });
  }

  /// GET /api/driver/profile/:id — public; a rider viewing their driver.
  Future<UserModel> driverById(String id) {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverProfileById(id));
      final map = _asMap(res.data);
      return UserModel.fromJson(
        map.mapField(['data.user', 'data', 'driver', 'profile', 'user']) ?? map,
      );
    });
  }

  /// GET /api/driver/profile/:id — rider-facing info: name, rating, vehicle and
  /// last known location (for the tracking screen).
  Future<DriverPublicInfo> driverPublicInfo(String id) {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.driverProfileById(id));
      final map = _asMap(res.data);
      final data = map.mapField(['data']) ?? map;
      return DriverPublicInfo.fromResponse(data);
    });
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};

  List<Map<String, dynamic>> _asList(dynamic data) {
    dynamic list = data;
    if (data is Map) {
      // Unwrap { data: ... } first, then look for the list (it may be the
      // value itself, or nested as data.trips / data.results / data.items).
      final inner = data['data'] ?? data;
      if (inner is List) {
        list = inner;
      } else if (inner is Map) {
        list = inner['trips'] ??
            inner['results'] ??
            inner['items'] ??
            data['trips'] ??
            data['results'] ??
            data['items'] ??
            const [];
      }
    }
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
