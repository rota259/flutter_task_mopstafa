part of 'chat_screen.dart';

/// Chat app bar: the other party's avatar, name and a live "typing…" line.
class _ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String otherName;
  final String? otherPhotoUrl;
  const _ChatAppBar({required this.otherName, required this.otherPhotoUrl});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                backgroundImage: (otherPhotoUrl ?? '').isNotEmpty
                    ? NetworkImage(otherPhotoUrl!)
                    : null,
                child: (otherPhotoUrl ?? '').isEmpty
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
                      otherName.isEmpty ? l10n.chatTitle : otherName,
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
}

/// The scrollable message list with a top "loading more" spinner.
class _MessageList extends StatelessWidget {
  final ScrollController scroll;
  final ChatState state;
  const _MessageList({required this.scroll, required this.state});

  @override
  Widget build(BuildContext context) {
    final myId = state.myUserId;
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: state.messages.length + (state.loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (state.loadingMore && index == 0) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final i = state.loadingMore ? index - 1 : index;
        final msg = state.messages[i];
        // Entrance animation, keyed by id so it only plays once per message.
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
}
