import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

part 'chat_composer_bars.dart';

/// Chat input bar. Two modes:
///  • idle    — image button, text field, and a send/mic button that swaps
///    based on whether there's text.
///  • recording — a pulsing mic, a running timer, cancel + send.
///
/// The widget owns recording/picking mechanics and hands finished results to
/// the callbacks; the [ChatCubit] handles upload + send.
class ChatComposer extends StatefulWidget {
  final ValueChanged<String> onSendText;
  final ValueChanged<String> onSendImage;
  final void Function(String path, int durationSeconds) onSendVoice;
  final VoidCallback onTyping;
  final VoidCallback onMicPermissionDenied;

  const ChatComposer({
    super.key,
    required this.onSendText,
    required this.onSendImage,
    required this.onSendVoice,
    required this.onTyping,
    required this.onMicPermissionDenied,
  });

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  final _recorder = AudioRecorder();

  bool _hasText = false;
  bool _recording = false;
  String? _recordPath;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has) widget.onTyping();
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    if (_recording) _recorder.stop();
    _recorder.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _sendText() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSendText(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  // ── Image ────────────────────────────────────────────────────────────────

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(l10n.chatSendImageTitle,
                style: AppTextStyles.h3(ctx).copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.photo_camera_outlined, color: AppColors.primary),
              title: Text(l10n.chatSourceCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: Text(l10n.chatSourceGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    // Compress on the way in: cap dimensions + quality so uploads stay small.
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (picked != null) widget.onSendImage(picked.path);
  }

  // ── Voice ──────────────────────────────────────────────────────────────

  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) {
      widget.onMicPermissionDenied();
      return;
    }
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/chat_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    _recordPath = path;
    _elapsed = Duration.zero;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
    });
    if (mounted) setState(() => _recording = true);
  }

  Future<void> _cancelRecording() async {
    _ticker?.cancel();
    await _recorder.stop();
    _recordPath = null;
    if (mounted) setState(() => _recording = false);
  }

  Future<void> _stopAndSend() async {
    _ticker?.cancel();
    final seconds = _elapsed.inSeconds;
    final path = await _recorder.stop();
    if (mounted) setState(() => _recording = false);
    if (path != null && seconds >= 1) {
      widget.onSendVoice(path, seconds);
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        8,
        8,
        8,
        8 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.grey200)),
      ),
      child: _recording
          ? _RecordingBar(
              elapsedText: _fmt(_elapsed),
              onCancel: _cancelRecording,
              onStop: _stopAndSend,
            )
          : _IdleBar(
              controller: _controller,
              hasText: _hasText,
              onPickImage: _pickImage,
              onSend: _sendText,
              onStartRecord: _startRecording,
            ),
    );
  }
}
