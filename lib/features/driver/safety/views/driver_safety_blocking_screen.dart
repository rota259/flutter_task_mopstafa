import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/driver_safety_cubit.dart';
import '../cubit/driver_safety_state.dart';

/// The mandatory, non-dismissable identity-check surface shown when a chat
/// safety flag demands a selfie. Rendered by [DriverSafetyGate] ABOVE the app
/// Navigator, so the driver can't route around it, go back online, or continue
/// the trip flow until they submit (or the window lapses and they're blocked).
class DriverSafetyBlockingScreen extends StatefulWidget {
  const DriverSafetyBlockingScreen({super.key});

  @override
  State<DriverSafetyBlockingScreen> createState() =>
      _DriverSafetyBlockingScreenState();
}

class _DriverSafetyBlockingScreenState
    extends State<DriverSafetyBlockingScreen> {
  String? _localPath; // captured, not yet submitted

  Future<void> _capture() async {
    final l10n = AppLocalizations.of(context);
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 70,
        maxWidth: 1280,
      );
      if (shot != null && mounted) setState(() => _localPath = shot.path);
    } catch (_) {
      // Keep the demand active; just surface the reason.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.safetyCheckCameraError)),
        );
      }
    }
  }

  String _fmt(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Opaque, full-bleed Material barrier — nothing behind it is reachable.
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: BlocBuilder<DriverSafetyCubit, DriverSafetyState>(
          builder: (context, state) {
            if (state.phase == SafetyPhase.submitted) {
              return _submitted(context, l10n);
            }
            return _demand(context, l10n, state);
          },
        ),
      ),
    );
  }

  Widget _demand(
    BuildContext context,
    AppLocalizations l10n,
    DriverSafetyState state,
  ) {
    final uploading = state.phase == SafetyPhase.uploading;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Icon(Icons.verified_user_outlined, color: AppColors.primary, size: 56),
          const SizedBox(height: 16),
          Text(
            l10n.safetyCheckTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.h2(context).copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.safetyCheckBody,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          _countdownPill(context, l10n, state.secondsRemaining),
          const SizedBox(height: 24),
          Expanded(child: Center(child: _preview(context, l10n, uploading, state))),
          if (state.error != null) ...[
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 12),
          ],
          _actions(context, l10n, uploading),
        ],
      ),
    );
  }

  Widget _countdownPill(BuildContext context, AppLocalizations l10n, int secs) {
    final urgent = secs <= 60;
    final color = urgent ? AppColors.error : AppColors.primary;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 18, color: color),
            const SizedBox(width: 8),
            Text(
              l10n.safetyCheckTimeLeft(_fmt(secs)),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(
    BuildContext context,
    AppLocalizations l10n,
    bool uploading,
    DriverSafetyState state,
  ) {
    if (_localPath == null) {
      return Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.grey100,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.grey300, width: 2),
        ),
        child: Icon(Icons.person_outline, size: 72, color: AppColors.grey400),
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        ClipOval(
          child: Image.file(File(_localPath!),
              width: 180, height: 180, fit: BoxFit.cover),
        ),
        if (uploading)
          SizedBox(
            width: 190,
            height: 190,
            child: CircularProgressIndicator(
              value: state.uploadProgress,
              strokeWidth: 3,
              color: AppColors.primary,
            ),
          ),
      ],
    );
  }

  Widget _actions(BuildContext context, AppLocalizations l10n, bool uploading) {
    final cubit = context.read<DriverSafetyCubit>();
    if (uploading) {
      return _primary(context, label: l10n.safetyCheckUploading, onTap: null);
    }
    if (_localPath == null) {
      return _primary(
        context,
        icon: Icons.photo_camera_rounded,
        label: l10n.safetyCheckTakeSelfie,
        onTap: _capture,
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: BorderSide(color: AppColors.grey300),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => setState(() => _localPath = null),
            child: Text(l10n.safetyCheckRetake),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _primary(
            context,
            label: l10n.safetyCheckSubmit,
            onTap: () => cubit.submitSelfie(_localPath!),
          ),
        ),
      ],
    );
  }

  Widget _primary(
    BuildContext context, {
    required String label,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        disabledBackgroundColor: AppColors.grey300,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _submitted(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle_outline, color: AppColors.success, size: 64),
          const SizedBox(height: 16),
          Text(
            l10n.safetyCheckSubmittedTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.h2(context).copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.safetyCheckSubmittedBody,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 28),
          _primary(
            context,
            label: l10n.safetyCheckContinue,
            onTap: () => context.read<DriverSafetyCubit>().acknowledgeSubmitted(),
          ),
        ],
      ),
    );
  }
}
