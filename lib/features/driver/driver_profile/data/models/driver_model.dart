import '../../../../../core/network/repository_base.dart';
import 'verification_model.dart';

/// Uber-Pro-style tier snapshot: current tier, points earned this calendar
/// month, and whether the ongoing rating/cancellation-rate requirements
/// needed to keep Gold+ are currently met. Backend: GET /api/driver/profile
/// and /api/driver/stats (`tierStatus`).
class DriverTierStatus {
  final String tier;
  final int points;
  final String? nextTier;
  final int pointsToNext;
  final bool ratingOk;
  final bool cancellationOk;
  final bool requirementsMet;

  const DriverTierStatus({
    required this.tier,
    required this.points,
    this.nextTier,
    required this.pointsToNext,
    required this.ratingOk,
    required this.cancellationOk,
    required this.requirementsMet,
  });

  static const fallback = DriverTierStatus(
    tier: 'blue',
    points: 0,
    nextTier: 'gold',
    pointsToNext: 50,
    ratingOk: true,
    cancellationOk: true,
    requirementsMet: true,
  );

  factory DriverTierStatus.fromJson(
    Map<String, dynamic> json, {
    required String fallbackTier,
  }) {
    return DriverTierStatus(
      tier: json.str(['tier']) ?? fallbackTier,
      points: json.integer(['points']) ?? 0,
      nextTier: json.str(['nextTier']),
      pointsToNext: json.integer(['pointsToNext']) ?? 0,
      ratingOk: json.boolean(['ratingOk']) ?? true,
      cancellationOk: json.boolean(['cancellationOk']) ?? true,
      requirementsMet: json.boolean(['requirementsMet']) ?? true,
    );
  }
}

class DriverModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final String licenseNumber;
  final String carMake;
  final String licensePlate;
  final String carModel;
  final String carColor;
  final String carYear;
  final double rating;
  final int totalReviews;
  final int completedTrips;
  final int targetTrips;
  final int dailyTargetTrips;
  final int dailyCompletedTrips;
  final int weeklyTargetTrips;
  final int weeklyCompletedTrips;
  final String onlineFor;
  final String joinDate;
  final double? acceptanceRate;
  final double? cancellationRate;
  final bool isOnline;
  final String status;
  final VerificationModel verification;
  final DriverTierStatus tierStatus;

  const DriverModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.photoUrl,
    required this.licenseNumber,
    required this.carMake,
    required this.licensePlate,
    required this.carModel,
    required this.carColor,
    required this.carYear,
    required this.rating,
    required this.totalReviews,
    required this.completedTrips,
    required this.targetTrips,
    this.dailyTargetTrips = 0,
    this.dailyCompletedTrips = 0,
    this.weeklyTargetTrips = 0,
    this.weeklyCompletedTrips = 0,
    required this.onlineFor,
    required this.joinDate,
    this.acceptanceRate,
    this.cancellationRate,
    required this.isOnline,
    required this.status,
    required this.verification,
    this.tierStatus = DriverTierStatus.fallback,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    final map = json.mapField(['data', 'driver', 'profile', 'user']) ?? json;
    final driverMap = json.mapField(['data.driver', 'driver']) ?? map;
    final userMap = json.mapField(['data.user', 'user']) ?? map;
    final vehicle = driverMap.mapField(['vehicleInfo', 'vehicle', 'car']) ??
        map.mapField(['vehicleInfo', 'vehicle', 'car']) ??
        const {};
    final goal = map.mapField(['goals', 'goal', 'weeklyGoal', 'tripGoal']) ??
        driverMap.mapField(['goals']) ??
        const {};

    // Stats can be at top level, under data, or under driver
    final stats = json.mapField(['data.stats', 'stats']) ??
        driverMap.mapField(['stats']) ??
        const {};

    // Completed trips from dedicated field, stats.totalTrips, or fallback
    final completedFromField = map.integer(['completedTrips']) ??
        json.integer(['data.completedTrips']) ??
        0;
    final completedFromStats = stats.integer(['totalTrips']) ?? 0;
    final completedTrips = completedFromField > 0 ? completedFromField : completedFromStats;

    // Rating from user object or top level
    final rating = userMap.dbl(['rating']) ??
        map.dbl(['rating']) ??
        0.0;

    // Total reviews from user or top level
    final totalReviews = userMap.integer(['totalRatings']) ??
        map.integer(['totalReviews', 'total_reviews', 'reviewCount']) ??
        0;

    final fallbackTier = driverMap.str(['tier']) ?? map.str(['tier']) ?? 'blue';
    final tierStatusMap = json.mapField(['data.tierStatus', 'tierStatus']);
    final tierStatus = tierStatusMap != null
        ? DriverTierStatus.fromJson(tierStatusMap, fallbackTier: fallbackTier)
        : DriverTierStatus(
            tier: fallbackTier,
            points: 0,
            nextTier: null,
            pointsToNext: 0,
            ratingOk: true,
            cancellationOk: true,
            requirementsMet: true,
          );

    return DriverModel(
      id: map.str(['id', '_id', 'userId']) ?? '',
      name: userMap.str(['fullName', 'name']) ??
          map.str(['name', 'fullName']) ??
          '',
      email: userMap.str(['email']) ?? map.str(['email']) ?? '',
      phone: userMap.str(['phone']) ?? map.str(['phone']) ?? '',
      photoUrl: map.str(['photoUrl', 'photo_url', 'photo', 'avatar']) ??
          userMap.str(['profilePhoto', 'photoUrl']) ??
          '',
      licenseNumber: map.str(['licenseNumber', 'license', 'licenseNo']) ??
          driverMap.str(['licenseNumber']) ??
          '',
      carMake: vehicle.str(['make', 'brand']) ?? '',
      licensePlate: vehicle.str(['plate', 'plateNumber', 'licensePlate']) ??
          driverMap.str(['licensePlate', 'plateNumber']) ??
          '',
      carModel: vehicle.str(['model', 'car_model']) ?? '',
      carColor: vehicle.str(['color', 'car_color']) ?? '',
      carYear: vehicle.str(['year', 'car_year']) ?? '',
      rating: rating,
      totalReviews: totalReviews,
      completedTrips: completedTrips,
      targetTrips: goal.integer(['weeklyTripTarget', 'targetTrips', 'target_trips']) ??
          stats.integer(['weeklyGoalMiles']) ??
          0,
      dailyTargetTrips: goal.integer(['dailyTripTarget']) ?? 0,
      dailyCompletedTrips: goal.integer(['dailyCompleted']) ??
          map.integer(['dailyCompleted']) ??
          0,
      weeklyTargetTrips: goal.integer(['weeklyTripTarget']) ?? 0,
      weeklyCompletedTrips: goal.integer(['weeklyCompleted']) ??
          map.integer(['weeklyCompleted']) ??
          0,
      onlineFor: map.str(['onlineFor', 'online_for', 'onlineDuration']) ??
          _formatOnlineMinutes(stats.dbl(['onlineHours'])),
      joinDate: map.str(['joinDate', 'join_date', 'memberSince', 'createdAt']) ??
          userMap.str(['createdAt', 'memberSince']) ??
          '',
      acceptanceRate: stats.dbl(['acceptanceRate']) ?? map.dbl(['acceptanceRate']),
      cancellationRate: stats.dbl(['cancellationRate']) ?? map.dbl(['cancellationRate']),
      isOnline: driverMap.boolean(['isOnline', 'isAvailable', 'online']) ??
          map.boolean(['isAvailable', 'is_online', 'online']) ??
          false,
      status: driverMap.str(['status']) ?? map.str(['status']) ?? '',
      verification: VerificationModel.fromJson(
        driverMap.mapField(['verification', 'documents', 'compliance']) ??
            map.mapField(['verification', 'documents', 'compliance']),
      ),
      tierStatus: tierStatus,
    );
  }

  static String _formatOnlineMinutes(double? hours) {
    if (hours == null || hours <= 0) return '';
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  String get vehicleDisplay =>
      [carColor, carMake, carModel].where((s) => s.isNotEmpty).join(' ');

  /// Whichever goal window is actually configured — weekly takes priority if
  /// set, else daily, else the legacy single `targetTrips` field. Previously
  /// the progress calc only ever looked at weekly/legacy fields, so a
  /// daily-only goal always computed against a target of 0 → hard 0%.
  bool get _usesWeeklyGoal => weeklyTargetTrips > 0;
  bool get _usesDailyGoal => !_usesWeeklyGoal && dailyTargetTrips > 0;

  int get activeGoalTarget {
    if (_usesWeeklyGoal) return weeklyTargetTrips;
    if (_usesDailyGoal) return dailyTargetTrips;
    return targetTrips;
  }

  int get activeGoalCompleted {
    if (_usesWeeklyGoal) return weeklyCompletedTrips;
    if (_usesDailyGoal) return dailyCompletedTrips;
    return completedTrips;
  }

  String get activeGoalPeriodLabel {
    if (_usesWeeklyGoal) return 'weekly';
    if (_usesDailyGoal) return 'daily';
    return '';
  }

  double get goalProgress {
    final target = activeGoalTarget;
    if (target <= 0) return 0;
    return (activeGoalCompleted / target).clamp(0.0, 1.0);
  }

  int get goalProgressPercent => (goalProgress * 100).round();

  /// Decimal-aware percent text — never collapses a real (>0) fraction down to
  /// "0%" the way a plain `.round()` on an int would (e.g. 1/300 → "0.3%",
  /// not "0%"). Whole-number percentages drop the decimal (e.g. "2%").
  String get goalProgressPercentText {
    final completed = activeGoalCompleted;
    final target = activeGoalTarget;
    if (completed <= 0 || target <= 0) return '0%';
    final percent = (completed / target) * 100;
    if (percent == percent.roundToDouble()) return '${percent.round()}%';
    return '${percent.toStringAsFixed(1)}%';
  }

  String get verificationStatusLabel => verification.overallStatusLabel;

  String get formattedJoinDate {
    if (joinDate.isEmpty) return '';
    final parsed = DateTime.tryParse(joinDate);
    if (parsed == null) return joinDate;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[parsed.month - 1]} ${parsed.year}';
  }

  String? get profilePhotoUrl {
    final item = verification.itemFor(VerificationDocumentType.profilePhoto);
    if (item.fileUrl != null && item.fileUrl!.isNotEmpty) {
      return item.fileUrl;
    }
    return photoUrl.isNotEmpty ? photoUrl : null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'photo_url': photoUrl,
    'licenseNumber': licenseNumber,
    'license_plate': licensePlate,
    'car_make': carMake,
    'car_model': carModel,
    'car_color': carColor,
    'car_year': carYear,
    'rating': rating,
    'total_reviews': totalReviews,
    'completed_trips': completedTrips,
    'target_trips': targetTrips,
    'online_for': onlineFor,
    'join_date': joinDate,
    if (acceptanceRate != null) 'acceptance_rate': acceptanceRate,
    if (cancellationRate != null) 'cancellation_rate': cancellationRate,
    'is_online': isOnline,
    'status': status,
    'verification': verification.toJson(),
  };

  DriverModel copyWith({
    bool? isOnline,
    VerificationModel? verification,
    int? completedTrips,
    int? dailyCompletedTrips,
    int? weeklyCompletedTrips,
  }) {
    return DriverModel(
      id: id,
      name: name,
      email: email,
      phone: phone,
      photoUrl: photoUrl,
      licenseNumber: licenseNumber,
      carMake: carMake,
      licensePlate: licensePlate,
      carModel: carModel,
      carColor: carColor,
      carYear: carYear,
      rating: rating,
      totalReviews: totalReviews,
      completedTrips: completedTrips ?? this.completedTrips,
      targetTrips: targetTrips,
      dailyTargetTrips: dailyTargetTrips,
      dailyCompletedTrips: dailyCompletedTrips ?? this.dailyCompletedTrips,
      weeklyTargetTrips: weeklyTargetTrips,
      weeklyCompletedTrips: weeklyCompletedTrips ?? this.weeklyCompletedTrips,
      onlineFor: onlineFor,
      joinDate: joinDate,
      acceptanceRate: acceptanceRate,
      cancellationRate: cancellationRate,
      isOnline: isOnline ?? this.isOnline,
      status: status,
      verification: verification ?? this.verification,
      tierStatus: tierStatus,
    );
  }
}
