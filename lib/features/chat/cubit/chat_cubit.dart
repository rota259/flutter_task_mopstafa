import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../../core/services/session_manager.dart';
import '../../../core/services/trip_socket_service.dart';
import '../data/chat_message_model.dart';
import '../data/chat_repo.dart';
import 'chat_state.dart';

/// Drives one trip's chat thread: history + pagination, real-time receive over
/// [TripSocketService] (with a slow poll fallback), optimistic sending with
/// Cloudinary upload progress, typing presence, and the safety-lock/closed
/// state. Media is uploaded client-side; only URLs hit the backend.
class ChatCubit extends Cubit<ChatState> {
  final ChatRepo _repo;
  final TripSocketService _socket;
  final SessionManager _session;
  final String tripId;

  StreamSubscription<Map<String, dynamic>>? _socketSub;
  Timer? _pollTimer;
  Timer? _typingClearTimer; // clears "other is typing" after a lull
  Timer? _typingStopDebounce; // sends "stopped typing" after I go idle
  bool _sentTyping = false;
  int _tempSeq = 0;

  // A safety poll in case the socket is down; incoming socket events also
  // trigger a targeted refresh, so this can be relaxed.
  static const Duration _pollInterval = Duration(seconds: 10);

  ChatCubit({
    required ChatRepo repo,
    required TripSocketService socket,
    required SessionManager session,
    required this.tripId,
  })  : _repo = repo,
        _socket = socket,
        _session = session,
        super(ChatState(myUserId: session.currentUserId));

  Future<void> init() async {
    _socket.joinTrip(tripId);
    _socketSub = _socket.stream.listen(_onSocketEvent);
    await _loadInitial();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _refreshLatest());
  }

  Future<void> _loadInitial() async {
    try {
      final page = await _repo.history(tripId);
      emit(state.copyWith(
        loading: false,
        messages: page.messages,
        hasMore: page.hasMore,
        chatClosed: page.chatClosed,
        lockedForSafety: page.lockedForSafety,
        clearError: true,
      ));
      unawaited(_repo.markRead(tripId));
    } on ApiError catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore || state.messages.isEmpty) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final oldest = state.messages.first.createdAt;
      final page = await _repo.history(tripId, before: oldest);
      emit(state.copyWith(
        loadingMore: false,
        hasMore: page.hasMore,
        messages: [...page.messages, ...state.messages],
      ));
    } on ApiError catch (e) {
      emit(state.copyWith(loadingMore: false, error: e.message));
    }
  }

  /// Pull anything newer than our last known message and merge (used by the
  /// poll fallback and on any incoming socket signal).
  Future<void> _refreshLatest() async {
    if (state.chatClosed) return;
    try {
      final page = await _repo.history(tripId);
      _mergeServer(page.messages);
      if (page.chatClosed || page.lockedForSafety) {
        emit(state.copyWith(
          chatClosed: true,
          lockedForSafety: page.lockedForSafety,
        ));
      }
    } on ApiError {
      // Non-fatal — the next tick/signal retries.
    }
  }

  // ── Sending ──────────────────────────────────────────────────────────────

  Future<void> sendText(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.chatClosed) return;
    _stopTyping();

    final temp = _optimistic(type: ChatMessageType.text, text: text);
    _appendLocal(temp);

    try {
      final saved = await _repo.sendText(tripId, text);
      _confirm(temp.id, saved);
    } on ApiError catch (e) {
      _markFailed(temp.id);
      // 403 with the safety copy means the moderation check locked the chat.
      if (e.statusCode == 403) {
        emit(state.copyWith(chatClosed: true, lockedForSafety: true));
      }
    }
  }

  Future<void> sendImage(String filePath) async {
    if (state.chatClosed) return;
    final temp = _optimistic(
      type: ChatMessageType.image,
      localPath: filePath,
      uploadProgress: 0,
    );
    _appendLocal(temp);
    await _uploadThenSend(
      temp,
      upload: () => CloudinaryService.uploadImage(
        filePath: filePath,
        onProgress: (sent, total) => _progress(temp.id, sent, total),
      ),
      send: (url) => _repo.sendImage(tripId, url),
    );
  }

  Future<void> sendVoice(String filePath, int durationSeconds) async {
    if (state.chatClosed) return;
    final temp = _optimistic(
      type: ChatMessageType.voice,
      localPath: filePath,
      durationSeconds: durationSeconds,
      uploadProgress: 0,
    );
    _appendLocal(temp);
    await _uploadThenSend(
      temp,
      upload: () => CloudinaryService.uploadAudio(
        filePath: filePath,
        onProgress: (sent, total) => _progress(temp.id, sent, total),
      ),
      send: (url) => _repo.sendVoice(tripId, url, durationSeconds),
    );
  }

  Future<void> _uploadThenSend(
    ChatMessageModel temp, {
    required Future<String> Function() upload,
    required Future<ChatMessageModel> Function(String url) send,
  }) async {
    try {
      final url = await upload();
      _replace(temp.id, temp.copyWith(clearProgress: true));
      final saved = await send(url);
      _confirm(temp.id, saved);
    } on ApiError catch (e) {
      _markFailed(temp.id);
      if (e.statusCode == 403) {
        emit(state.copyWith(chatClosed: true, lockedForSafety: true));
      }
    } catch (_) {
      // Cloudinary/upload failure.
      _markFailed(temp.id);
    }
  }

  // ── Typing presence ────────────────────────────────────────────────────

  void onTyping() {
    if (state.chatClosed) return;
    if (!_sentTyping) {
      _sentTyping = true;
      _socket.sendTyping(tripId, isTyping: true);
    }
    _typingStopDebounce?.cancel();
    _typingStopDebounce = Timer(const Duration(seconds: 2), _stopTyping);
  }

  void _stopTyping() {
    _typingStopDebounce?.cancel();
    if (_sentTyping) {
      _sentTyping = false;
      _socket.sendTyping(tripId, isTyping: false);
    }
  }

  // ── Socket events ──────────────────────────────────────────────────────

  void _onSocketEvent(Map<String, dynamic> event) {
    if (event['tripId'] != null && '${event['tripId']}' != tripId) return;
    switch ('${event['type']}') {
      case 'new_chat_message':
        _refreshLatest();
        break;
      case 'chat_locked':
        emit(state.copyWith(chatClosed: true, lockedForSafety: true));
        break;
      case 'chat_typing':
        _handleTyping(event['isTyping'] == true, '${event['senderId'] ?? ''}');
        break;
      case 'trip_status':
        final status = '${event['status'] ?? ''}';
        if (status == 'completed' || status == 'cancelled') {
          emit(state.copyWith(chatClosed: true));
        }
        break;
    }
  }

  void _handleTyping(bool isTyping, String senderId) {
    // Ignore my own echo.
    if (senderId.isNotEmpty && senderId == state.myUserId) return;
    _typingClearTimer?.cancel();
    emit(state.copyWith(otherTyping: isTyping));
    if (isTyping) {
      _typingClearTimer = Timer(const Duration(seconds: 4), () {
        if (!isClosed) emit(state.copyWith(otherTyping: false));
      });
    }
  }

  // ── Message list helpers ───────────────────────────────────────────────

  ChatMessageModel _optimistic({
    required ChatMessageType type,
    String? text,
    String? localPath,
    int? durationSeconds,
    double? uploadProgress,
  }) {
    return ChatMessageModel(
      id: 'temp_${_tempSeq++}',
      type: type,
      text: text,
      localPath: localPath,
      durationSeconds: durationSeconds,
      senderId: state.myUserId ?? '',
      createdAt: DateTime.now(),
      sending: true,
      uploadProgress: uploadProgress,
    );
  }

  void _appendLocal(ChatMessageModel m) {
    emit(state.copyWith(messages: [...state.messages, m], clearError: true));
  }

  void _replace(String id, ChatMessageModel next) {
    emit(state.copyWith(
      messages: [
        for (final m in state.messages) if (m.id == id) next else m,
      ],
    ));
  }

  void _progress(String id, int sent, int total) {
    if (total <= 0) return;
    final m = _byId(id);
    if (m == null) return;
    _replace(id, m.copyWith(uploadProgress: sent / total));
  }

  void _confirm(String tempId, ChatMessageModel saved) {
    // Drop the temp, and only add the saved one if it isn't already present
    // (a poll/socket refresh may have merged it first).
    final exists = state.messages.any((m) => m.id == saved.id);
    final next = <ChatMessageModel>[
      for (final m in state.messages)
        if (m.id != tempId) m,
      if (!exists) saved,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    emit(state.copyWith(messages: next));
  }

  void _markFailed(String tempId) {
    final m = _byId(tempId);
    if (m == null) return;
    _replace(tempId, m.copyWith(sending: false, failed: true, clearProgress: true));
  }

  /// Merge server messages by id (append new, keep optimistic temps that
  /// haven't been confirmed yet).
  void _mergeServer(List<ChatMessageModel> serverMsgs) {
    if (serverMsgs.isEmpty) return;
    final byId = {for (final m in state.messages) m.id: m};
    var changed = false;
    for (final m in serverMsgs) {
      if (!byId.containsKey(m.id)) {
        byId[m.id] = m;
        changed = true;
      }
    }
    if (!changed) return;
    final merged = byId.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    emit(state.copyWith(messages: merged));
    unawaited(_repo.markRead(tripId));
  }

  ChatMessageModel? _byId(String id) {
    for (final m in state.messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<void> retry(String failedId) async {
    final m = _byId(failedId);
    if (m == null || !m.failed) return;
    // Remove the failed placeholder and re-send from its source.
    emit(state.copyWith(
      messages: [for (final x in state.messages) if (x.id != failedId) x],
    ));
    switch (m.type) {
      case ChatMessageType.text:
        await sendText(m.text ?? '');
        break;
      case ChatMessageType.image:
        if (m.localPath != null) await sendImage(m.localPath!);
        break;
      case ChatMessageType.voice:
        if (m.localPath != null) {
          await sendVoice(m.localPath!, m.durationSeconds ?? 0);
        }
        break;
    }
  }

  @override
  Future<void> close() {
    _stopTyping();
    _socket.leaveTrip(tripId);
    _socketSub?.cancel();
    _pollTimer?.cancel();
    _typingClearTimer?.cancel();
    _typingStopDebounce?.cancel();
    return super.close();
  }
}
