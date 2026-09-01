import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_composer.dart';

/// Shared in-trip chat screen used by BOTH the rider and driver apps.
///
/// The caller supplies the [ChatCubit] via [create] (already scoped to the
/// trip and the app's own auth context) plus the other party's display
/// name/photo. Same visual language for both roles; each passes its own
/// repo/socket/session.
class ChatView extends StatelessWidget {
  final ChatCubit Function(BuildContext) create;
  final String otherName;
  final String? otherPhotoUrl;

  const ChatView({
    super.key,
    required this.create,
    required this.otherName,
    this.otherPhotoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChatCubit>(
      create: (ctx) => create(ctx)..init(),
      child: _ChatView(otherName: otherName, otherPhotoUrl: otherPhotoUrl),
    );
  }
}

class _ChatView extends StatefulWidget {
  final String otherName;
  final String? otherPhotoUrl;
  const _ChatView({this.otherName = '', this.otherPhotoUrl});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _scroll = ScrollController();
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Near the top → page in older messages.
    if (_scroll.hasClients && _scroll.position.pixels <= 80) {
      context.read<ChatCubit>().loadMore();
    }
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final target = _scroll.position.maxScrollExtent;
      if (animated) {
        _scroll.animateTo(target,
            duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context, l10n),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<ChatCubit, ChatState>(
              listenWhen: (a, b) => a.messages.length != b.messages.length,
              listener: (context, state) {
                // Auto-scroll when a new message lands at the bottom.
                if (state.messages.length > _lastCount) {
                  _scrollToBottom(animated: _lastCount != 0);
                }
                _lastCount = state.messages.length;
              },
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.messages.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.chatEmpty,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }
                return _messageList(context, state);
              },
            ),
          ),
          _footer(context, l10n),
        ],
      ),
    );
  }

  Widget _messageList(BuildContext context, ChatState state) {
    final myId = state.myUserId;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: state.messages.length + (state.loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (state.loadingMore && index == 0) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final i = state.loadingMore ? index - 1 : index;
        final msg = state.messages[i];
        // Entrance animation: fade + slight upward slide, keyed by id so it
        // only plays once per message.
        return _AnimatedIn(
          key: ValueKey(msg.id),
          child: ChatBubble(
            message: msg,
            isMine: msg.isMine(myId),
            onRetry: () => context.read<ChatCubit>().retry(msg.id),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AppLocalizations l10n) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0.5,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
      title: BlocBuilder<ChatCubit, ChatState>(
        buildWhen: (a, b) => a.otherTyping != b.otherTyping,
        builder: (context, state) {
          return Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.grey200,
                backgroundImage: (widget.otherPhotoUrl ?? '').isNotEmpty
                    ? NetworkImage(widget.otherPhotoUrl!)
                    : null,
                child: (widget.otherPhotoUrl ?? '').isEmpty
                    ? Icon(Icons.person, color: AppColors.grey400)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.otherName.isEmpty ? l10n.chatTitle : widget.otherName,
                      style: AppTextStyles.bodyLarge(context)
                          .copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (state.otherTyping)
                      Text(
                        l10n.chatTyping,
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _footer(BuildContext context, AppLocalizations l10n) {
    return BlocBuilder<ChatCubit, ChatState>(
      buildWhen: (a, b) =>
          a.chatClosed != b.chatClosed ||
          a.lockedForSafety != b.lockedForSafety,
      builder: (context, state) {
        if (state.chatClosed) {
          return _closedBanner(context, l10n, state.lockedForSafety);
        }
        final cubit = context.read<ChatCubit>();
        return ChatComposer(
          onSendText: cubit.sendText,
          onSendImage: cubit.sendImage,
          onSendVoice: cubit.sendVoice,
          onTyping: cubit.onTyping,
          onMicPermissionDenied: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.chatMicPermission)),
            );
          },
        );
      },
    );
  }

  Widget _closedBanner(
    BuildContext context,
    AppLocalizations l10n,
    bool safety,
  ) {
    final text = safety ? l10n.chatSafetyClosedRider : l10n.chatClosedTripEnded;
    final icon = safety ? Icons.shield_outlined : Icons.lock_outline;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20, 16, 20, 16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        border: Border(top: BorderSide(color: AppColors.grey200)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textSecondary, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-shot fade + slide-up entrance for a newly inserted bubble.
class _AnimatedIn extends StatefulWidget {
  final Widget child;
  const _AnimatedIn({super.key, required this.child});

  @override
  State<_AnimatedIn> createState() => _AnimatedInState();
}

class _AnimatedInState extends State<_AnimatedIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(curve),
        child: widget.child,
      ),
    );
  }
}
