import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/repository_base.dart';
import 'models/notification_model.dart';

class NotificationsPage {
  final List<NotificationModel> notifications;
  final int unreadCount;

  const NotificationsPage({required this.notifications, required this.unreadCount});
}

/// Rider notifications — GET /api/notifications (+unreadCount) and
/// PATCH .../read-all | .../:id/read to clear the bell badge.
class NotificationsRepo with RepositoryBase {
  final DioClient _client;

  NotificationsRepo(this._client);

  Future<NotificationsPage> getNotifications() {
    return guard(() async {
      final res = await _client.dio.get(ApiEndpoints.notifications);
      final map = res.data is Map
          ? Map<String, dynamic>.from(res.data as Map)
          : <String, dynamic>{};
      final data = map.mapField(['data']) ?? map;
      final list = (data['notifications'] as List?) ?? const [];
      return NotificationsPage(
        notifications: list
            .whereType<Map>()
            .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        unreadCount: data.integer(['unreadCount']) ?? 0,
      );
    });
  }

  Future<void> markAllRead() {
    return guard(() async {
      await _client.dio.patch(ApiEndpoints.notificationsReadAll);
    });
  }

  Future<void> markOneRead(String id) {
    return guard(() async {
      await _client.dio.patch(ApiEndpoints.notificationRead(id));
    });
  }
}
