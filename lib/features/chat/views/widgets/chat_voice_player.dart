import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

/// Play/pause voice-note bubble content: a round button, a seekable progress
/// bar, and an elapsed/total timer. Colours are passed in so the same widget
/// works on the crimson "mine" bubble and the neutral "theirs" bubble.
class ChatVoicePlayer extends StatefulWidget {
  final String? url; // remote (Cloudinary)
  final String? localPath; // optimistic local preview
  final int durationSeconds; // known duration (from recorder)
  final Color accent; // waveform/handle/icon
  final Color track; // inactive track

  const ChatVoicePlayer({
    super.key,
    required this.durationSeconds,
    required this.accent,
    required this.track,
    this.url,
    this.localPath,
  });

  @override
  State<ChatVoicePlayer> createState() => _ChatVoicePlayerState();
}

class _ChatVoicePlayerState extends State<ChatVoicePlayer> {
  late final AudioPlayer _player = AudioPlayer();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _total = Duration(seconds: widget.durationSeconds);
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _stateSub = _player.onPlayerStateChanged.listen((s) {
      if (!mounted) return;
      setState(() => _playing = s == PlayerState.playing);
      if (s == PlayerState.completed) {
        setState(() {
          _playing = false;
          _position = Duration.zero;
        });
      }
    });
    _player.onDurationChanged.listen((d) {
      if (mounted && d > Duration.zero) setState(() => _total = d);
    });
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.pause();
      return;
    }
    // Prefer the uploaded URL; fall back to the local file (optimistic).
    if (widget.url != null) {
      await _player.play(UrlSource(widget.url!));
    } else if (widget.localPath != null) {
      await _player.play(DeviceFileSource(widget.localPath!));
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString();
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = _total.inMilliseconds == 0
        ? Duration(seconds: widget.durationSeconds)
        : _total;
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final remaining = _playing || _position > Duration.zero
        ? _position
        : total;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _toggle,
          customBorder: const CircleBorder(),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: widget.accent.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: widget.accent,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 120,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: widget.track,
                  valueColor: AlwaysStoppedAnimation(widget.accent),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _fmt(remaining),
                style: TextStyle(fontSize: 11, color: widget.accent),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
