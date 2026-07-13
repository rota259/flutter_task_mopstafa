import '../../../../core/network/repository_base.dart';

/// A single notification as returned by GET /api/notifications.
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final createdRaw = json.str(['createdAt']);
    return NotificationModel(
      id: json.str(['id', '_id']) ?? '',
      title: json.str(['title']) ?? '',
      body: json.str(['body']) ?? '',
      type: json.str(['type']) ?? '',
      isRead: json.boolean(['isRead']) ?? false,
      createdAt: createdRaw != null ? DateTime.tryParse(createdRaw) : null,
    );
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        body: body,
        type: type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );
}
