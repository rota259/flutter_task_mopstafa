import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/shimmer_skeleton.dart';
import '../../../injection_container.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../data/profile_repo.dart';
import 'widgets/rider_avatar.dart';

part 'widgets/profile_header.dart';
part 'widgets/profile_details.dart';
part 'widgets/profile_stat_card.dart';
part 'widgets/profile_info_row.dart';
part 'widgets/profile_skeleton.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isUploadingPhoto = false;

  Future<void> _pickImage(BuildContext context) async {
    if (_isUploadingPhoto) return;
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null || !context.mounted) return;

    setState(() => _isUploadingPhoto = true);
    try {
      final updatedUser =
          await sl<ProfileRepo>().uploadProfilePhoto(image.path);
      if (!mounted) return;
      context.read<AuthCubit>().setUser(updatedUser);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profilePhotoUploadError('$e'))),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        backgroundColor: AppColors.grey50,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.profileTitle, style: AppTextStyles.h2(context)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.primary),
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          // No cached user yet (first launch) — show a shimmer skeleton rather
          // than a half-empty page while /me resolves.
          if (state is AuthLoading) return const _ProfileSkeleton();
          final user = state is Authenticated ? state.user : null;
          final name = user?.name ?? l10n.fallbackUserName;
          final rating = user?.rating ?? 5.0;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProfileHeader(
                  photoUrl: user?.photoUrl,
                  name: name,
                  rating: rating,
                  isUploading: _isUploadingPhoto,
                  onTapAvatar: () => _pickImage(context),
                ),
                SizedBox(height: context.heightPct(16)),
                _StatsRow(totalTrips: user?.totalTrips ?? 0, rating: rating),
                SizedBox(height: context.heightPct(28)),
                _PersonalInfo(
                  name: name,
                  email: user?.email ?? '',
                  phone: user?.phone ?? '',
                ),
                SizedBox(height: context.heightPct(40)),
              ],
            ),
          );
        },
      ),
    );
  }
}
