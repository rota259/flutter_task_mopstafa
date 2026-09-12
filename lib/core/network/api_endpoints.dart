class ApiEndpoints {
  ApiEndpoints._(); 

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://192.168.1.33:3000',

  );

  // ── Auth ────────────────────────────────────────────────────────────────
  static const String register = '/api/auth/register';
  static const String verifyOtp = '/api/auth/verify-otp';
  static const String resendOtp = '/api/auth/resend-otp';
  static const String login = '/api/auth/login';
  // NOTE: there is no GET /api/auth/me route on the backend — session
  // restore uses the equivalent, already-protected /api/users/me instead.
  static const String me = '/api/users/me';
  static const String deleteAccount = '/api/auth/delete-account';

  // ── User (profile, saved locations) ────────────────────────────────────
  static const String usersMe = '/api/users/me';
  static const String savedLocations = '/api/users/me/saved-locations';
  static String savedLocation(String label) =>
      '/api/users/me/saved-locations/$label';

  // ── Notifications (rider) ──────────────────────────────────────────────
  static const String notifications = '/api/notifications';
  static const String notificationsReadAll = '/api/notifications/read-all';
  static String notificationRead(String id) => '/api/notifications/$id/read';

  // ── Wallet (rider) ──────────────────────────────────────────────────────
  static const String wallet = '/api/wallet';
  static const String walletTransactions = '/api/wallet/transactions';
  static const String walletRecharge = '/api/wallet/recharge';
  static String walletRechargeStatus(String transactionId) =>
      '/api/wallet/recharge/$transactionId/status';
  static const String walletCards = '/api/wallet/cards';
  static String walletCard(String cardId) => '/api/wallet/cards/$cardId';
  static String walletCardDefault(String cardId) =>
      '/api/wallet/cards/$cardId/default';

  // ── Map ─────────────────────────────────────────────────────────────────
  static const String geocode = '/api/map/geocode';
  static const String reverseGeocode = '/api/map/reverse-geocode';
  static const String route = '/api/map/route';
  static const String searchPlaces = '/api/map/search-places';

  // ── In-trip chat (rider ↔ driver) ──────────────────────────────────────
  static String chat(String tripId) => '/api/trips/$tripId/chat';
  static String chatRead(String tripId) => '/api/trips/$tripId/chat/read';

  // ── Trips ───────────────────────────────────────────────────────────────
  static const String trips = '/api/trips';
  static const String requestTrip = '/api/trips/request';
  static const String availableTrips = '/api/trips/available';
  static String trip(String id) => '/api/trips/$id';
  static String acceptTrip(String id) => '/api/trips/$id/accept';
  static String arrivedTrip(String id) => '/api/trips/$id/arrived';
  static String startTrip(String id) => '/api/trips/$id/start';
  // Backend route is /:id/end (not /complete).
  static String completeTrip(String id) => '/api/trips/$id/end';
  static String cancelTrip(String id) => '/api/trips/$id/cancel';
  static String rateTrip(String id) => '/api/trips/$id/rate';
  static const String activeTrip = '/api/trips/active';
  static const String tripHistory = '/api/trips/history';

  // ── Driver ──────────────────────────────────────────────────────────────
  // Status & location
  static const String driverStatus = '/api/driver/status';
  static const String driverLocation = '/api/driver/location';

  // Profile
  static const String driverProfile = '/api/driver/profile';
  static String driverProfileById(String id) => '/api/driver/profile/$id';
  static const String driverEditProfile = '/api/driver/profile/me';
  static const String driverProfilePhoto = '/api/driver/profile/photo';

  // Data
  static const String driverStats = '/api/driver/stats';
  static const String driverEarnings = '/api/driver/earnings';
  static const String driverBalance = '/api/driver/balance';
  static const String driverBalanceRecharge = '/api/driver/balance/recharge';
  static String driverBalanceRechargeStatus(String transactionId) =>
      '/api/driver/balance/recharge/$transactionId/status';
  static const String driverBonus = '/api/driver/bonus';
  static const String driverTrips = '/api/driver/trips';

  // Goals
  static const String driverGoals = '/api/driver/goals';

  // Vehicle
  static const String driverVehicle = '/api/driver/vehicle';

  // Payout
  static const String driverWallet = '/api/driver/wallet';
  static const String driverBank = '/api/driver/bank';
  static const String driverPayoutMethod = '/api/driver/payout-method';

  // Documents
  static const String driverDocuments = '/api/driver/documents';
  static String driverDocumentUpload(String type) =>
      '/api/driver/documents/$type';

  // Selfie / identity checks (incl. chat-safety escalation)
  static const String driverSelfieCheck = '/api/driver/selfie-check';
  static const String driverSelfieStatus = '/api/driver/selfie-check/status';

  // ── Safety (rider) ──────────────────────────────────────────────────────
  static const String liveShareStart = '/api/safety/live-share/start';
  static String liveShareLocation(String token) =>
      '/api/safety/live-share/$token/location';
  static String liveShareStop(String token) =>
      '/api/safety/live-share/$token/stop';

  // ── Health ──────────────────────────────────────────────────────────────
  static const String health = '/health';
}
