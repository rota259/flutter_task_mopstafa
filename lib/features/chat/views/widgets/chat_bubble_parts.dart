part of 'chat_bubble.dart';

/// Image message content: network/local image, upload overlay and a
/// fullscreen tap target.
class _BubbleImage extends StatelessWidget {
  final ChatMessageModel message;
  const _BubbleImage({required this.message});

  Widget _brokenImage() => Container(
        width: 200,
        height: 140,
        color: AppColors.grey200,
        child: Icon(Icons.broken_image_outlined, color: AppColors.grey400),
      );

  @override
  Widget build(BuildContext context) {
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
      onTap: url == null ? null : () => showFullscreenImage(context, url),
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
}

/// Bubble footer: timestamp plus (for own messages) sending/read status, or a
/// tap-to-retry row when a send failed.
class _BubbleFooter extends StatelessWidget {
  final ChatMessageModel message;
  final bool isMine;
  final Color subFg;
  final VoidCallback onRetry;
  const _BubbleFooter({
    required this.message,
    required this.isMine,
    required this.subFg,
    required this.onRetry,
  });

  String _time(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ap = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ap';
  }

  @override
  Widget build(BuildContext context) {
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
        Text(_time(message.createdAt),
            style: TextStyle(color: subFg, fontSize: 10)),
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
}
