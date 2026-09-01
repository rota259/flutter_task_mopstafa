import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/chat_message_model.dart';
import 'chat_image_viewer.dart';
import 'chat_voice_player.dart';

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
                  _footer(context, subFg),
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
        return _imageContent(context);
    }
  }

  Widget _imageContent(BuildContext context) {
    final url = message.mediaUrl;
    final local = message.localPath;
    final uploading = message.uploadProgress != null;

    Widget img;
    if (url != null) {
      img = Image.network(url, width: 200, height: 200, fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _brokenImage());
    } else if (local != null) {
      img = Image.file(File(local), width: 200, height: 200, fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _brokenImage());
    } else {
      img = _brokenImage();
    }

    return GestureDetector(
      onTap: url == null
          ? null
          : () => showFullscreenImage(context, url),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            img,
            if (uploading)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.35),
                  child: Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        value: message.uploadProgress,
                        strokeWidth: 3,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _brokenImage() => Container(
        width: 200,
        height: 140,
        color: AppColors.grey200,
        child: Icon(Icons.broken_image_outlined, color: AppColors.grey400),
      );

  Widget _footer(BuildContext context, Color subFg) {
    final l10n = AppLocalizations.of(context);
    if (message.failed) {
      return GestureDetector(
        onTap: onRetry,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 13, color: AppColors.error),
            const SizedBox(width: 4),
            Text(
              l10n.chatTapToRetry,
              style: TextStyle(
                color: AppColors.error,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_time(message.createdAt), style: TextStyle(color: subFg, fontSize: 10)),
        if (isMine) ...[
          const SizedBox(width: 4),
          if (message.sending)
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(strokeWidth: 1.4, color: subFg),
            )
          else
            Icon(
              message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
              size: 14,
              color: subFg,
            ),
        ],
      ],
    );
  }

  String _time(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ap = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ap';
  }
}
