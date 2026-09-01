import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_composer.dart';

part 'chat_screen_parts.dart';
part 'chat_screen_footer.dart';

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
      appBar: _ChatAppBar(
        otherName: widget.otherName,
        otherPhotoUrl: widget.otherPhotoUrl,
      ),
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
                    child: Text(l10n.chatEmpty,
                        style: TextStyle(color: AppColors.textSecondary)),
                  );
                }
                return _MessageList(scroll: _scroll, state: state);
              },
            ),
          ),
          const _ChatFooter(),
        ],
      ),
    );
  }
}
