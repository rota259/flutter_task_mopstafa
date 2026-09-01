import '../../../core/network/repository_base.dart';

enum ChatMessageType { text, voice, image }

ChatMessageType _typeFromString(String? s) {
  switch (s) {
    case 'voice':
      return ChatMessageType.voice;
    case 'image':
      return ChatMessageType.image;
    default:
      return ChatMessageType.text;
  }
}

String chatTypeToString(ChatMessageType t) => switch (t) {
      ChatMessageType.voice => 'voice',
      ChatMessageType.image => 'image',
      ChatMessageType.text => 'text',
    };

/// One chat message. Mirrors the backend `ChatMessage` shape and adds a few
/// client-only fields for optimistic sends (upload progress / send failure).
class ChatMessageModel {
  final String id;
  final ChatMessageType type;
  final String? text; // text messages
  final String? mediaUrl; // voice/image (Cloudinary URL)
  final int? durationSeconds; // voice
  final String senderId;
  final DateTime createdAt;
  final bool isRead;

  // ── Client-only (optimistic outbound) ──────────────────────────────────
  /// A locally-created message still uploading/sending. `null` when confirmed.
  final double? uploadProgress; // 0..1 while a media upload is in flight
  final bool sending;
  final bool failed;
  /// Local file path for previewing media before/while it uploads.
  final String? localPath;

  const ChatMessageModel({
    required this.id,
    required this.type,
    required this.senderId,
    required this.createdAt,
    this.text,
    this.mediaUrl,
    this.durationSeconds,
    this.isRead = false,
    this.uploadProgress,
    this.sending = false,
    this.failed = false,
    this.localPath,
  });

  bool isMine(String? myUserId) => myUserId != null && senderId == myUserId;

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    // `sender` may be a populated object ({_id, fullName,...}) or a bare id.
    final rawSender = json['sender'];
    final senderId = rawSender is Map
        ? '${rawSender['_id'] ?? rawSender['id'] ?? ''}'
        : '${rawSender ?? ''}';
    return ChatMessageModel(
      id: '${json['_id'] ?? json['id'] ?? ''}',
      type: _typeFromString(json.str(['type'])),
      text: json.str(['message']),
      mediaUrl: json.str(['mediaUrl']),
      durationSeconds: json['duration'] is num
          ? (json['duration'] as num).round()
          : null,
      senderId: senderId,
      createdAt:
          DateTime.tryParse('${json['createdAt'] ?? ''}')?.toLocal() ??
              DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }

  ChatMessageModel copyWith({
    String? id,
    String? mediaUrl,
    double? uploadProgress,
    bool? sending,
    bool? failed,
    String? localPath,
    bool clearProgress = false,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      type: type,
      text: text,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      durationSeconds: durationSeconds,
      senderId: senderId,
      createdAt: createdAt,
      isRead: isRead,
      uploadProgress: clearProgress ? null : (uploadProgress ?? this.uploadProgress),
      sending: sending ?? this.sending,
      failed: failed ?? this.failed,
      localPath: localPath ?? this.localPath,
    );
  }
}
