import '../../../core/network/repository_base.dart';

class DriverStatsModel {
  final int totalTrips;
  final double totalDistanceKm;
  final double onlineHours;
  final double acceptanceRate;
  final double cancellationRate;
  final double weeklyGoalMiles;
  final double weeklyGoalProgress;
  final String tier;
  final String memberSince;

  DriverStatsModel({
    required this.totalTrips,
    required this.totalDistanceKm,
    required this.onlineHours,
    required this.acceptanceRate,
    required this.cancellationRate,
    required this.weeklyGoalMiles,
    required this.weeklyGoalProgress,
    required this.tier,
    required this.memberSince,
  });

  factory DriverStatsModel.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.containsKey('data') 
        ? Map<String, dynamic>.from(rawJson['data'] as Map? ?? {}) 
        : rawJson;
    return DriverStatsModel(
      totalTrips: map.integer(['totalTrips']) ?? 0,
      totalDistanceKm: map.dbl(['totalDistanceKm']) ?? 0,
      onlineHours: map.dbl(['onlineHours']) ?? 0,
      acceptanceRate: map.dbl(['acceptanceRate']) ?? 0,
      cancellationRate: map.dbl(['cancellationRate']) ?? 0,
      weeklyGoalMiles: map.dbl(['weeklyGoalMiles']) ?? 0,
      weeklyGoalProgress: map.dbl(['weeklyGoalProgress']) ?? 0,
      tier: map.str(['tier']) ?? 'Standard',
      memberSince: map.str(['memberSince']) ?? '',
    );
  }
}

class DriverBalanceModel {
  final double pendingBalance;
  final double totalLifetime;
  final String currency;

  /// Separate ledger: what the driver owes the platform (10% commission per
  /// completed trip), distinct from [pendingBalance] (owed TO the driver).
  final double platformBalance;
  final bool isBlocked;
  final double blockThreshold;

  DriverBalanceModel({
    required this.pendingBalance,
    required this.totalLifetime,
    required this.currency,
    this.platformBalance = 0,
    this.isBlocked = false,
    this.blockThreshold = -100,
  });

  factory DriverBalanceModel.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.containsKey('data')
        ? Map<String, dynamic>.from(rawJson['data'] as Map? ?? {})
        : rawJson;
    final platformBalance = map.dbl(['platformBalance']) ?? 0;
    final blockThreshold = map.dbl(['blockThreshold']) ?? -100;
    return DriverBalanceModel(
      pendingBalance: map.dbl(['pendingBalance', 'balance']) ?? 0,
      totalLifetime: map.dbl(['totalLifetime']) ?? 0,
      currency: map.str(['currency']) ?? 'EGP',
      platformBalance: platformBalance,
      isBlocked: map.boolean(['isBlocked']) ?? (platformBalance <= blockThreshold),
      blockThreshold: blockThreshold,
    );
  }
}

/// Result of PATCH /api/driver/balance/recharge — either the recharge
/// finished immediately (mock gateway: `status == 'completed'`, balance
/// fields populated) or it's awaiting payment (real gateway: `status ==
/// 'pending'`, [paymentUrl] is where the app opens the payment webview).
class RechargeInitiateResult {
  final String transactionId;
  final String status;
  final String? paymentUrl;
  final double? platformBalance;
  final bool? isBlocked;

  RechargeInitiateResult({
    required this.transactionId,
    required this.status,
    this.paymentUrl,
    this.platformBalance,
    this.isBlocked,
  });

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';

  factory RechargeInitiateResult.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.containsKey('data')
        ? Map<String, dynamic>.from(rawJson['data'] as Map? ?? {})
        : rawJson;
    return RechargeInitiateResult(
      transactionId: map.str(['transactionId']) ?? '',
      status: map.str(['status']) ?? 'pending',
      paymentUrl: map.str(['paymentUrl']),
      platformBalance: map.dbl(['platformBalance']),
      isBlocked: map.boolean(['isBlocked']),
    );
  }
}

/// Result of GET /api/driver/balance/recharge/:id/status — polled by the app
/// after the driver finishes the payment webview.
class RechargeStatusResult {
  final String status; // 'pending' | 'completed' | 'failed'
  final double amount;
  final double platformBalance;
  final bool isBlocked;

  RechargeStatusResult({
    required this.status,
    required this.amount,
    required this.platformBalance,
    required this.isBlocked,
  });

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isPending => status == 'pending';

  factory RechargeStatusResult.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.containsKey('data')
        ? Map<String, dynamic>.from(rawJson['data'] as Map? ?? {})
        : rawJson;
    return RechargeStatusResult(
      status: map.str(['status']) ?? 'pending',
      amount: map.dbl(['amount']) ?? 0,
      platformBalance: map.dbl(['platformBalance']) ?? 0,
      isBlocked: map.boolean(['isBlocked']) ?? false,
    );
  }
}

class DriverBonusModel {
  final int target;
  final int completed;
  final double reward;
  final String currency;
  final String tier;
  final bool achieved;

  DriverBonusModel({
    required this.target,
    required this.completed,
    required this.reward,
    required this.currency,
    required this.tier,
    required this.achieved,
  });

  factory DriverBonusModel.fromJson(Map<String, dynamic> rawJson) {
    final map = rawJson.containsKey('data') 
        ? Map<String, dynamic>.from(rawJson['data'] as Map? ?? {}) 
        : rawJson;
    return DriverBonusModel(
      target: map.integer(['target']) ?? 1,
      completed: map.integer(['completed']) ?? 0,
      reward: map.dbl(['reward']) ?? 0,
      currency: map.str(['currency']) ?? 'EGP',
      tier: map.str(['tier']) ?? 'Standard',
      achieved: map['achieved'] == true,
    );
  }
}
