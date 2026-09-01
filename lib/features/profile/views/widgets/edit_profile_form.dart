part of '../edit_profile_view.dart';

/// The editable profile form: avatar, change-photo action, error message,
/// the name/email/phone fields and the save button.
class _EditProfileForm extends StatelessWidget {
  final String? photoUrl;
  final bool isUploadingPhoto;
  final VoidCallback onPickPhoto;
  final String? error;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final bool isSaving;
  final VoidCallback onSave;

  const _EditProfileForm({
    required this.photoUrl,
    required this.isUploadingPhoto,
    required this.onPickPhoto,
    required this.error,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(context.widthPct(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: PressableScale(
              onTap: onPickPhoto,
              child: RiderAvatar(
                photoUrl: photoUrl,
                radius: context.widthPct(46),
                isLoading: isUploadingPhoto,
              ),
            ),
          ),
          SizedBox(height: context.heightPct(8)),
          Center(
            child: TextButton(
              onPressed: onPickPhoto,
              child: Text(l10n.editChangePhoto),
            ),
          ),
          SizedBox(height: context.heightPct(16)),
          if (error != null) ...[
            Text(error!,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.error)),
            SizedBox(height: context.heightPct(12)),
          ],
          TextField(
            controller: nameController,
            decoration: _editFieldDecoration(context, l10n.authFullName),
          ),
          SizedBox(height: context.heightPct(16)),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _editFieldDecoration(context, l10n.profileEmail),
          ),
          SizedBox(height: context.heightPct(16)),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: _editFieldDecoration(context, l10n.profilePhone),
          ),
          SizedBox(height: context.heightPct(28)),
          PressableScale(
            enabled: !isSaving,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.grey300,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.widthPct(50)),
                ),
              ),
              onPressed: isSaving ? null : onSave,
              child: isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text(
                      l10n.editSaveChanges,
                      style: AppTextStyles.button(context).copyWith(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _editFieldDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.grey50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.widthPct(14)),
        borderSide: BorderSide.none,
      ),
    );
  }
