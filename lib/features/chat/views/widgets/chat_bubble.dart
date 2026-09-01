import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/chat_message_model.dart';
import 'chat_image_viewer.dart';
import 'chat_voice_player.dart';

part 'chat_bubble_parts.dart';

/// A single chat row. Own messages align right on a crimson bubble; the other
/// party aligns left on a neutral surface. Text/image/voice all render here.
/// Theme-aware — every colour comes from [AppColors].
class ChatBubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool isMine;
  final VoidCallback onRetry;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMine,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bg = isMine ? AppColors.primary : AppColors.grey100;
    final fg = isMine ? Colors.white : AppColors.textPrimary;
    final subFg = isMine
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.textSecondary;

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isMine ? 18 : 4),
      bottomRight: Radius.circular(isMine ? 4 : 18),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.74,
              ),
              padding: _padding(),
              decoration: BoxDecoration(color: bg, borderRadius: radius),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _content(context, l10n, fg, subFg),
                  const SizedBox(height: 4),
                  _BubbleFooter(
                    message: message,
                    isMine: isMine,
                    subFg: subFg,
                    onRetry: onRetry,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  EdgeInsets _padding() {
    // Images get a tight frame; text/voice get comfortable padding.
    if (message.type == ChatMessageType.image) {
      return const EdgeInsets.all(4);
    }
    return const EdgeInsets.symmetric(horizontal: 14, vertical: 10);
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    Color fg,
    Color subFg,
  ) {
    switch (message.type) {
      case ChatMessageType.text:
        return Text(
          message.text ?? '',
          style: TextStyle(color: fg, fontSize: 15, height: 1.3),
        );
      case ChatMessageType.voice:
        return ChatVoicePlayer(
          url: message.mediaUrl,
          localPath: message.localPath,
          durationSeconds: message.durationSeconds ?? 0,
          accent: fg,
          track: (isMine ? Colors.white : AppColors.grey400)
              .withValues(alpha: 0.35),
        );
      case ChatMessageType.image:
        return _BubbleImage(message: message);
    }
  }
}
