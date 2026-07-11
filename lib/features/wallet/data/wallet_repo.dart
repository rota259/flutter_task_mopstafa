import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/repository_base.dart';
import 'wallet_models.dart';

/// Rider wallet — balance (can go negative from cancellation fees), recharge
/// via the shared Paymob/mock gateway, and transaction history. Mirrors the
/// driver-side recharge pattern (`DriverRepo`) but targets the generic
/// `/api/wallet/*` endpoints, which the backend already fully implements.
class WalletRepo with RepositoryBase {
  final DioClient _client;

  WalletRepo(this._client);

  Future<WalletModel> getWallet() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.wallet);
      return WalletModel.fromJson(_asMap(res.data));
    });
  }

  Future<List<WalletTransactionModel>> getTransactions({
    int page = 1,
    int limit = 20,
  }) {
    return guard(() async {
      final res = await _client.dio.get(
        ApiEndpoints.walletTransactions,
        queryParameters: {'page': page, 'limit': limit},
      );
      final map = _asMap(res.data);
      final body = map.mapField(['data']) ?? map;
      final list = body['transactions'];
      if (list is! List) return const <WalletTransactionModel>[];
      return list
          .whereType<Map>()
          .map((e) =>
              WalletTransactionModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    });
  }

  /// method is 'wallet' (mobile wallet) or 'card' — Paymob's Unified Checkout
  /// page lets the rider pick either regardless; this is bookkeeping only.
  Future<RechargeInitiateResult> initiateRecharge({
    required double amount,
    required String method,
  }) {
    return guard(() async {
      final res = await _client.dio.patch(
        ApiEndpoints.walletRecharge,
        data: {'amount': amount, 'method': method},
      );
      return RechargeInitiateResult.fromJson(_asMap(res.data));
    });
  }

  Future<RechargeStatusResult> getRechargeStatus(String transactionId) {
    return guard(() async {
      final res = await _client.dio.get(
        ApiEndpoints.walletRechargeStatus(transactionId),
      );
      return RechargeStatusResult.fromJson(_asMap(res.data));
    });
  }

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
}
