import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/repository_base.dart';
import 'chat_message_model.dart';

/// A page of chat history plus the thread's closed/locked flags.
class ChatHistory {
  final List<ChatMessageModel> messages;
  final bool hasMore;
  final bool chatClosed;
  final bool lockedForSafety;

  const ChatHistory({
    required this.messages,
    required this.hasMore,
    required this.chatClosed,
    required this.lockedForSafety,
  });
}

/// In-trip chat HTTP repo (`/api/trips/:id/chat`). Real-time delivery is
/// handled separately by [TripSocketService]; this covers history, sending,
/// and read receipts. Media (voice/image) is uploaded to Cloudinary by the
/// caller first — only the resulting URL is sent here, never bytes.
class ChatRepo with RepositoryBase {
  final DioClient _client;

  ChatRepo(this._client);

  Future<ChatHistory> history(String tripId, {DateTime? before, int limit = 30}) {
    return guard(() async {
      final res = await _client.dio.get(
        ApiEndpoints.chat(tripId),
        queryParameters: {
          'limit': limit,
          if (before != null) 'before': before.toUtc().toIso8601String(),
        },
      );
      final body = _data(res.data);
      final rawList = body['messages'];
      final messages = (rawList is List)
          ? rawList
              .whereType<Map>()
              .map((e) => ChatMessageModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <ChatMessageModel>[];
      final pagination = body['pagination'];
      final hasMore = pagination is Map && pagination['hasMore'] == true;
      return ChatHistory(
        messages: messages,
        hasMore: hasMore,
        chatClosed: body['chatClosed'] == true,
        lockedForSafety: body['lockedForSafety'] == true,
      );
    });
  }

  /// Returns the persisted message (with its server id).
  Future<ChatMessageModel> sendText(String tripId, String text) {
    return _send(tripId, {'type': 'text', 'message': text});
  }

  Future<ChatMessageModel> sendImage(String tripId, String mediaUrl) {
    return _send(tripId, {'type': 'image', 'mediaUrl': mediaUrl});
  }

  Future<ChatMessageModel> sendVoice(
    String tripId,
    String mediaUrl,
    int durationSeconds,
  ) {
    return _send(tripId, {
      'type': 'voice',
      'mediaUrl': mediaUrl,
      'duration': durationSeconds,
    });
  }

  Future<ChatMessageModel> _send(String tripId, Map<String, dynamic> data) {
    return guard(() async {
      final res = await _client.dio.post(ApiEndpoints.chat(tripId), data: data);
      final body = _data(res.data);
      final msg = body['chatMessage'];
      return ChatMessageModel.fromJson(
        msg is Map ? Map<String, dynamic>.from(msg) : const {},
      );
    });
  }

  Future<void> markRead(String tripId) {
    return guard(() async {
      await _client.dio.post(ApiEndpoints.chatRead(tripId));
    });
  }

  /// Unwrap the `{ success, message, data }` envelope.
  Map<String, dynamic> _data(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final data = map.mapField(['data']);
      return data ?? map;
    }
    return <String, dynamic>{};
  }
}
