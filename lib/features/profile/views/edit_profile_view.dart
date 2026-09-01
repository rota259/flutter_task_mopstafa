import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/network/api_error.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../injection_container.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../data/profile_repo.dart';
import 'widgets/rider_avatar.dart';

/// Lets the rider update every editable field of their profile (photo, name,
/// email, phone) through the single backend endpoint that already supports
/// all of them (`PATCH /api/users/me`).
class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  String? _pendingPhotoUrl;
  bool _isUploadingPhoto = false;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().state;
    final u = user is Authenticated ? user.user : null;
    _nameController = TextEditingController(text: u?.name ?? '');
    _emailController = TextEditingController(text: u?.email ?? '');
    _phoneController = TextEditingController(text: u?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_isUploadingPhoto) return;
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;

    setState(() {
      _isUploadingPhoto = true;
      _error = null;
    });
    try {
      final updatedUser =
          await sl<ProfileRepo>().uploadProfilePhoto(image.path);
      if (!mounted) return;
      context.read<AuthCubit>().setUser(updatedUser);
      setState(() => _pendingPhotoUrl = updatedUser.photoUrl);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = AppLocalizations.of(context).editPhotoError);
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty || email.isEmpty || phone.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).editAllRequired);
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final updatedUser = await sl<ProfileRepo>().updateMe(
        name: name,
        email: email,
        phone: phone,
      );
      if (!mounted) return;
      context.read<AuthCubit>().setUser(updatedUser);
      context.pop();
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = AppLocalizations.of(context).editGenericError);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthCubit>().state;
    final currentPhoto =
        _pendingPhotoUrl ?? (authState is Authenticated ? authState.user.photoUrl : null);

    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        backgroundColor: AppColors.grey50,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.editProfileTitle, style: AppTextStyles.h2(context)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(context.widthPct(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: PressableScale(
                onTap: _pickPhoto,
                child: RiderAvatar(
                  photoUrl: currentPhoto,
                  radius: context.widthPct(46),
                  isLoading: _isUploadingPhoto,
                ),
              ),
            ),
            SizedBox(height: context.heightPct(8)),
            Center(
              child: TextButton(
                onPressed: _pickPhoto,
                child: Text(l10n.editChangePhoto),
              ),
            ),
            SizedBox(height: context.heightPct(16)),
            if (_error != null) ...[
              Text(
                _error!,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.error),
              ),
              SizedBox(height: context.heightPct(12)),
            ],
            TextField(
              controller: _nameController,
              decoration: _fieldDecoration(context, l10n.authFullName),
            ),
            SizedBox(height: context.heightPct(16)),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _fieldDecoration(context, l10n.profileEmail),
            ),
            SizedBox(height: context.heightPct(16)),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _fieldDecoration(context, l10n.profilePhone),
            ),
            SizedBox(height: context.heightPct(28)),
            PressableScale(
              enabled: !_isSaving,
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
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.editSaveChanges,
                        style: AppTextStyles.button(context)
                            .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(BuildContext context, String label) {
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
}
