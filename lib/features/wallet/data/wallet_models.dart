import '../../../core/network/repository_base.dart';

class WalletTransactionModel {
  final String id;
  final double amount;
  final String type; // credit | debit | refund | topup | withdrawal
  final String description;
  final String? tripId;
  final DateTime? createdAt;

  const WalletTransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    this.tripId,
    this.createdAt,
  });

  bool get isDebit => type == 'debit' || type == 'withdrawal';

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    final createdAtStr = json.str(['createdAt']);
    return WalletTransactionModel(
      id: json.str(['_id', 'id']) ?? '',
      amount: json.dbl(['amount']) ?? 0,
      type: json.str(['type']) ?? 'credit',
      description: json.str(['description']) ?? '',
      tripId: json.str(['tripId']),
      createdAt: createdAtStr != null ? DateTime.tryParse(createdAtStr) : null,
    );
  }
}

class WalletModel {
  final double balance;
  final String currency;
  final List<WalletTransactionModel> transactions;

  const WalletModel({
    required this.balance,
    required this.currency,
    required this.transactions,
  });

  bool get isNegative => balance < 0;

  factory WalletModel.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.mapField(['data.wallet', 'wallet', 'data']) ?? rawJson;
    final txList = map['transactions'];
    return WalletModel(
      balance: map.dbl(['balance']) ?? 0,
      currency: map.str(['currency']) ?? 'EGP',
      transactions: txList is List
          ? txList
              .whereType<Map>()
              .map((e) =>
                  WalletTransactionModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}

class RechargeInitiateResult {
  final String transactionId;
  final String status; // pending | completed | failed
  final String? paymentUrl;
  final double? balance;
  final bool? isBlocked;

  const RechargeInitiateResult({
    required this.transactionId,
    required this.status,
    this.paymentUrl,
    this.balance,
    this.isBlocked,
  });

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';

  factory RechargeInitiateResult.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.mapField(['data']) ?? rawJson;
    return RechargeInitiateResult(
      transactionId: map.str(['transactionId']) ?? '',
      status: map.str(['status']) ?? 'pending',
      paymentUrl: map.str(['paymentUrl']),
      balance: map.dbl(['balance']),
      isBlocked: map.boolean(['isBlocked']),
    );
  }
}

class RechargeStatusResult {
  final String status; // pending | completed | failed
  final double amount;
  final double balance;
  final bool isBlocked;

  const RechargeStatusResult({
    required this.status,
    required this.amount,
    required this.balance,
    required this.isBlocked,
  });

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isPending => status == 'pending';

  factory RechargeStatusResult.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.mapField(['data']) ?? rawJson;
    return RechargeStatusResult(
      status: map.str(['status']) ?? 'pending',
      amount: map.dbl(['amount']) ?? 0,
      balance: map.dbl(['balance']) ?? 0,
      isBlocked: map.boolean(['isBlocked']) ?? false,
    );
  }
}
