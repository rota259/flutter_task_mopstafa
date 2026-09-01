part of 'chat_composer.dart';

/// Idle composer row: image button, text field and a send/mic button.
class _IdleBar extends StatelessWidget {
  final TextEditingController controller;
  final bool hasText;
  final VoidCallback onPickImage;
  final VoidCallback onSend;
  final VoidCallback onStartRecord;
  const _IdleBar({
    required this.controller,
    required this.hasText,
    required this.onPickImage,
    required this.onSend,
    required this.onStartRecord,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IconButton(
          icon: Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary),
          onPressed: onPickImage,
        ),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(maxHeight: 120),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.chatInputHint,
                hintStyle: TextStyle(color: AppColors.textSecondary),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
        ),
        const SizedBox(width: 6),
        _RoundButton(
          icon: hasText ? Icons.send_rounded : Icons.mic_none_rounded,
          onTap: hasText ? onSend : onStartRecord,
        ),
      ],
    );
  }
}

/// Recording row: delete, pulsing dot, elapsed timer and send.
class _RecordingBar extends StatelessWidget {
  final String elapsedText;
  final VoidCallback onCancel;
  final VoidCallback onStop;
  const _RecordingBar({
    required this.elapsedText,
    required this.onCancel,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.delete_outline, color: AppColors.error),
          onPressed: onCancel,
        ),
        const _RecordingPulse(),
        const SizedBox(width: 12),
        Text(elapsedText, style: AppTextStyles.bodyLarge(context)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(l10n.chatRecording,
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        _RoundButton(icon: Icons.send_rounded, onTap: onStop),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

/// Pulsing red dot shown while recording.
class _RecordingPulse extends StatefulWidget {
  const _RecordingPulse();

  @override
  State<_RecordingPulse> createState() => _RecordingPulseState();
}

class _RecordingPulseState extends State<_RecordingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_c),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
      ),
    );
  }
}
