part of 'voice_recorder_sheet.dart';

class _RecordingBody extends StatelessWidget {
  final String elapsed;
  final VoidCallback onStop;
  const _RecordingBody({required this.elapsed, required this.onStop});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.mic, color: AppColors.error, size: 48),
        const SizedBox(height: 12),
        Text(AppLocalizations.of(context).vrRecording,
            style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(elapsed, style: AppTextStyles.bodyLarge(context)),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          ),
          onPressed: onStop,
          icon: const Icon(Icons.stop, color: Colors.white),
          label: Text(AppLocalizations.of(context).vrStopSend, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _UploadingBody extends StatelessWidget {
  const _UploadingBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(AppLocalizations.of(context).vrUploading, style: AppTextStyles.bodyLarge(context)),
      ],
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;
  final VoidCallback onClose;
  final VoidCallback? onRetry;
  const _ErrorBody({required this.message, required this.onClose, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, color: AppColors.error, size: 40),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center, style: AppTextStyles.bodyMedium(context)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: onClose, child: Text(AppLocalizations.of(context).actionClose)),
            if (onRetry != null) ...[
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: onRetry,
                child: Text(AppLocalizations.of(context).actionRetry, style: TextStyle(color: Colors.white)),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ContactPickerBody extends StatelessWidget {
  final void Function(EmergencyContactModel? contact) onPick;
  const _ContactPickerBody({required this.onPick});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SafetyCubit, SafetyState>(
      builder: (context, state) {
        final contacts = state.contacts;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 40),
            const SizedBox(height: 8),
            Center(
              child: Text(AppLocalizations.of(context).vrUploaded,
                  style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                contacts.isEmpty
                    ? AppLocalizations.of(context).vrAddContactHint
                    : AppLocalizations.of(context).vrWhoReceive,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            if (contacts.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: contacts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final c = contacts[i];
                    return ListTile(
                      tileColor: AppColors.grey50,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      leading: Icon(Icons.person_outline, color: AppColors.primary),
                      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(c.relation),
                      onTap: () => onPick(c),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => onPick(null),
              child: Text(AppLocalizations.of(context).vrShareElse),
            ),
          ],
        );
      },
    );
  }
}
