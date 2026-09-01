import 'package:equatable/equatable.dart';

import '../data/chat_message_model.dart';

class ChatState extends Equatable {
  final bool loading; // initial history load
  final bool loadingMore; // older-page load
  final bool hasMore;
  final List<ChatMessageModel> messages; // oldest → newest
  final bool chatClosed; // trip ended OR safety-locked (no input)
  final bool lockedForSafety; // specifically safety-locked (special banner)
  final bool otherTyping;
  final String? myUserId;
  final String? error;

  const ChatState({
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = false,
    this.messages = const [],
    this.chatClosed = false,
    this.lockedForSafety = false,
    this.otherTyping = false,
    this.myUserId,
    this.error,
  });

  ChatState copyWith({
    bool? loading,
    bool? loadingMore,
    bool? hasMore,
    List<ChatMessageModel>? messages,
    bool? chatClosed,
    bool? lockedForSafety,
    bool? otherTyping,
    String? myUserId,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      hasMore: hasMore ?? this.hasMore,
      messages: messages ?? this.messages,
      chatClosed: chatClosed ?? this.chatClosed,
      lockedForSafety: lockedForSafety ?? this.lockedForSafety,
      otherTyping: otherTyping ?? this.otherTyping,
      myUserId: myUserId ?? this.myUserId,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        loading,
        loadingMore,
        hasMore,
        messages,
        chatClosed,
        lockedForSafety,
        otherTyping,
        myUserId,
        error,
      ];
}
