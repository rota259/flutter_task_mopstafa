import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../cubit/safety_cubit.dart';
import '../../cubit/safety_state.dart';
import '../../data/models/emergency_contact_model.dart';

part 'voice_recorder_bodies.dart';

/// Record → upload → pick a trusted contact → share. Self-contained bottom
/// sheet; the only thing it shares with [SafetyCubit] is read-only access to
/// the saved contacts list for the picker step.
Future<void> showVoiceRecorderSheet(BuildContext context) {
  final cubit = context.read<SafetyCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const _VoiceRecorderSheet(),
    ),
  );
}

enum _Stage { recording, uploading, uploadFailed, pickContact }

class _VoiceRecorderSheet extends StatefulWidget {
  const _VoiceRecorderSheet();

  @override
  State<_VoiceRecorderSheet> createState() => _VoiceRecorderSheetState();
}

class _VoiceRecorderSheetState extends State<_VoiceRecorderSheet> {
  final _recorder = AudioRecorder();
  _Stage _stage = _Stage.recording;
  String? _error;
  String? _localPath;
  String? _uploadedUrl;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    // Abandoned mid-recording (sheet dismissed) — stop and discard so the
    // mic isn't left open and no orphaned temp file is left behind.
    if (_stage == _Stage.recording) {
      _recorder.stop();
    }
    _recorder.dispose();
    if (_stage != _Stage.pickContact && _localPath != null) {
      File(_localPath!).delete().catchError((_) => File(_localPath!));
    }
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        setState(() =>
            _error = AppLocalizations.of(context).vrMicRequired);
        return;
      }
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/safety_recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
      });
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = AppLocalizations.of(context).vrStartFailed(e.toString()));
    }
  }

  Future<void> _stopAndUpload() async {
    _ticker?.cancel();
    final path = await _recorder.stop();
    if (path == null) {
      setState(() => _error = AppLocalizations.of(context).vrRecordFailed);
      return;
    }
    _localPath = path;
    await _upload();
  }

  Future<void> _upload() async {
    setState(() {
      _stage = _Stage.uploading;
      _error = null;
    });
    try {
      final url = await CloudinaryService.uploadAudio(filePath: _localPath!);
      _uploadedUrl = url;
      // Safely uploaded — the local copy is no longer needed.
      final path = _localPath!;
      unawaited(File(path).delete().catchError((_) => File(path)));
      if (mounted) setState(() => _stage = _Stage.pickContact);
    } catch (e) {
      if (mounted) {
        setState(() {
          _stage = _Stage.uploadFailed;
          _error = '$e';
        });
      }
    }
  }

  Future<void> _shareWith(EmergencyContactModel? contact) async {
    final url = _uploadedUrl;
    if (url == null) return;
    final text = contact == null
        ? "Hi, here's a voice recording from my ride:\n$url\n\nSent from Za2zo2a Safety."
        : "Hi ${contact.name}, here's a voice recording from my ride:\n$url\n\nSent from Za2zo2a Safety.";
    try {
      await Share.share(text, subject: AppLocalizations.of(context).vrShareSubject);
    } catch (_) {
      // Ignore — the sheet still closes below; the rider can retry sharing
      // the link from their own share history if needed.
    }
    if (mounted) Navigator.of(context).pop();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.grey200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            _buildBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_error != null && _stage == _Stage.recording) {
      return _ErrorBody(
        message: _error!,
        onClose: () => Navigator.of(context).pop(),
      );
    }
    switch (_stage) {
      case _Stage.recording:
        return _RecordingBody(elapsed: _fmt(_elapsed), onStop: _stopAndUpload);
      case _Stage.uploading:
        return const _UploadingBody();
      case _Stage.uploadFailed:
        return _ErrorBody(
          message: AppLocalizations.of(context).vrUploadFailed(_error ?? ""),
          onClose: () => Navigator.of(context).pop(),
          onRetry: _upload,
        );
      case _Stage.pickContact:
        return _ContactPickerBody(onPick: _shareWith);
    }
  }
}
