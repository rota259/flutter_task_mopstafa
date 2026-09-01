part of 'chat_screen.dart';

/// The bottom area: either the composer or a "chat closed" banner.
class _ChatFooter extends StatelessWidget {
  const _ChatFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ChatCubit, ChatState>(
      buildWhen: (a, b) =>
          a.chatClosed != b.chatClosed ||
          a.lockedForSafety != b.lockedForSafety,
      builder: (context, state) {
        if (state.chatClosed) {
          return _ClosedBanner(safety: state.lockedForSafety);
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
}

/// Banner shown when the chat is closed (trip ended or locked for safety).
class _ClosedBanner extends StatelessWidget {
  final bool safety;
  const _ClosedBanner({required this.safety});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = safety ? l10n.chatSafetyClosedRider : l10n.chatClosedTripEnded;
    final icon = safety ? Icons.shield_outlined : Icons.lock_outline;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, 16 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        border: Border(top: BorderSide(color: AppColors.grey200)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: TextStyle(color: AppColors.textSecondary, height: 1.3)),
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
