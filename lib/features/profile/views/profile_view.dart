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
          final email = user?.email ?? '';
          final phone = user?.phone ?? '';
          final rating = user?.rating ?? 5.0;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ───── PROFILE HEADER SECTION ─────
                Container(
                  color: AppColors.background,
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: context.heightPct(28),
                    horizontal: context.widthPct(24),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => _pickImage(context),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            RiderAvatar(
                              photoUrl: user?.photoUrl,
                              radius: context.widthPct(46),
                              isLoading: _isUploadingPhoto,
                            ),
                            Positioned(
                              bottom: -context.heightPct(2),
                              right: -context.widthPct(4),
                              child: Container(
                                padding: EdgeInsets.all(context.widthPct(6)),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: context.fontPct(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: context.heightPct(20)),

                      Text(
                        name,
                        style: AppTextStyles.h2(
                          context,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: context.heightPct(6)),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star,
                              color: AppColors.warning,
                              size: context.fontPct(16)),
                          SizedBox(width: context.widthPct(4)),
                          Text(
                            rating.toStringAsFixed(1),
                            style: AppTextStyles.bodyMedium(context).copyWith(
                                color: AppColors.warning,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: context.heightPct(4)),

                      Text(
                        l10n.profileFallbackTitle,
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: context.heightPct(16)),

                // ───── STATS ROW ─────
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: context.widthPct(20)),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.directions_car,
                          label: l10n.profileTotalTrips,
                          value: '${user?.totalTrips ?? 0}',
                          unit: '',
                        ),
                      ),
                      SizedBox(width: context.widthPct(16)),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.star,
                          label: l10n.profileRating,
                          value: rating.toStringAsFixed(1),
                          unit: '★',
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: context.heightPct(28)),

                // ───── PERSONAL INFORMATION ─────
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.widthPct(20),
                  ),
                  child: Text(
                    l10n.profileSectionPersonal,
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: context.heightPct(12)),

                Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: context.widthPct(20),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(context.widthPct(12)),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: l10n.authFullName,
                        value: name,
                        showDivider: true,
                        showCheck: false,
                        onTap: () => context.push('/profile/edit'),
                      ),
                      _InfoRow(
                        icon: Icons.mail_outline,
                        label: l10n.profileEmail,
                        value: email,
                        showDivider: true,
                        showCheck: true,
                        onTap: () => context.push('/profile/edit'),
                      ),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: l10n.profilePhone,
                        value: phone,
                        showDivider: false,
                        showCheck: true,
                        onTap: () => context.push('/profile/edit'),
                      ),
                    ],
                  ),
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

// ─────────────────────────────────────────
// Stat Card Widget
// ─────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(10)),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(context.widthPct(8)),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: context.widthPct(22),
            ),
          ),
          SizedBox(height: context.heightPct(12)),
          Text(
            label,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: context.heightPct(4)),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: AppTextStyles.h2(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Info Row Widget
// ─────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;
  final bool showCheck;
  final VoidCallback onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.showDivider,
    required this.showCheck,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(16),
              vertical: context.heightPct(16),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: AppColors.grey400,
                  size: context.widthPct(20),
                ),
                SizedBox(width: context.widthPct(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: AppColors.textSecondary,
                          fontSize: context.fontPct(11),
                        ),
                      ),
                      SizedBox(height: context.heightPct(2)),
                      Text(
                        value,
                        style: AppTextStyles.bodyLarge(context).copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showCheck)
                  Container(
                    padding: EdgeInsets.all(context.widthPct(4)),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: Icon(
                      Icons.check,
                      color: AppColors.primary,
                      size: context.fontPct(12),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: AppColors.grey100,
            indent: context.widthPct(52),
          ),
      ],
    );
  }
}

/// Shimmer placeholder shown on first launch while the profile is fetched
/// (before any cached user exists).
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: context.heightPct(28)),
          Container(
            width: context.widthPct(92),
            height: context.widthPct(92),
            decoration: BoxDecoration(
              color: AppColors.grey200,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(height: context.heightPct(16)),
          SkeletonBox(width: context.widthPct(160), height: context.heightPct(18)),
          SizedBox(height: context.heightPct(10)),
          SkeletonBox(width: context.widthPct(220), height: context.heightPct(12)),
          SizedBox(height: context.heightPct(28)),
          const SkeletonListTile(),
          const SkeletonListTile(),
          const SkeletonListTile(),
        ],
      ),
    );
  }
}
