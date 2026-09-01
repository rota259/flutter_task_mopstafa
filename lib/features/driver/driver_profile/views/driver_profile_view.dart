import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../../core/services/session_manager.dart';
import '../../../../injection_container.dart';
import '../../../../l10n/app_localizations.dart';
import '../data/models/driver_model.dart';
import '../data/models/verification_model.dart';
import '../cubit/driver_profile_cubit.dart';
import '../cubit/driver_profile_state.dart';
import 'widgets/driver_preferences_card.dart';
import 'widgets/driver_tier_badge.dart';
import 'widgets/goal_progress_card.dart';
import 'widgets/lifetime_highlights.dart';
import 'widgets/profile_header.dart';
import 'widgets/verification_section.dart';
import '../../driver_home/widgets/driver_bottom_nav.dart';

class DriverProfileView extends StatefulWidget {
  const DriverProfileView({super.key});

  @override
  State<DriverProfileView> createState() => _DriverProfileViewState();
}

class _DriverProfileViewState extends State<DriverProfileView> {
  @override
  void initState() {
    super.initState();
    context.read<DriverProfileCubit>().loadProfile();
  }

  Future<void> _pickAndUpload(VerificationDocumentType type) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    try {
      if (type == VerificationDocumentType.profilePhoto) {
        await context.read<DriverProfileCubit>().uploadProfilePhoto(image.path);
      } else {
        await context.read<DriverProfileCubit>().uploadDocument(
              type: type,
              filePath: image.path,
            );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).driverUploadFailed('$e')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        title: Text(l10n.driverProfileTitle, style: AppTextStyles.h2(context)),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<DriverProfileCubit, DriverProfileState>(
        builder: (context, state) {
          if (state is DriverProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DriverProfileError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<DriverProfileCubit>().loadProfile(),
                      child: Text(AppLocalizations.of(context).actionRetry),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = switch (state) {
            DriverProfileLoaded(:final profile) => profile,
            DriverProfileUpdating(:final profile) => profile,
            _ => null,
          };

          if (profile == null) {
            return const SizedBox.shrink();
          }

          final isUpdating = state is DriverProfileUpdating;

          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileHeader(
                      profile: profile,
                      onPhotoTap: () => _pickAndUpload(
                        VerificationDocumentType.profilePhoto,
                      ),
                    ),
                    SizedBox(height: context.heightPct(16)),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.widthPct(20),
                      ),
                      child: Column(
                        children: [
                          _VehicleCard(profile: profile),
                          SizedBox(height: context.heightPct(16)),
                          GoalProgressCard(profile: profile),
                          SizedBox(height: context.heightPct(16)),
                          TierProgressCard(profile: profile),
                          SizedBox(height: context.heightPct(24)),
                          LifetimeHighlights(profile: profile),
                          SizedBox(height: context.heightPct(24)),
                          VerificationSection(
                            verification: profile.verification,
                            onUploadTap: _pickAndUpload,
                          ),
                          SizedBox(height: context.heightPct(24)),
                          // Driver has no Settings screen — this is the
                          // driver's dark-mode/language entry point.
                          const DriverPreferencesCard(),
                          SizedBox(height: context.heightPct(24)),
                          PressableScale(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFC2185B),
                                side: BorderSide(color: Colors.pink.shade100),
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(context.widthPct(50)),
                                ),
                              ),
                              onPressed: () => _switchToRider(context),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.swap_horiz, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.driverSwitchToRider,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: context.heightPct(12)),
                          PressableScale(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pink.shade50,
                                foregroundColor: const Color(0xFFC2185B),
                                elevation: 0,
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(context.widthPct(50)),
                                ),
                              ),
                              onPressed: () async {
                                await context.read<AuthCubit>().logout();
                                if (context.mounted) context.go('/login');
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.logout, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.driverSignOut,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: context.heightPct(32)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isUpdating)
                const ColoredBox(
                  color: Color(0x33000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: const DriverBottomNav(activeIndex: 3),
    );
  }

  Future<void> _switchToRider(BuildContext context) async {
    final session = sl<SessionManager>();
    final hasRiderSession = await session.hasRiderSession();
    if (hasRiderSession) {
      await session.swapToRider();
      if (context.mounted) context.go('/home');
    } else {
      if (context.mounted) context.push('/login');
    }
  }
}

class _VehicleCard extends StatelessWidget {
  final DriverModel profile;

  const _VehicleCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final hasVehicle = profile.licensePlate.isNotEmpty ||
        profile.vehicleDisplay.isNotEmpty;

    return PressableScale(
      onTap: () => _showVehicleDialog(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.widthPct(20)),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(context.widthPct(20)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context).driverCurrentVehicle,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Icon(Icons.edit, color: AppColors.grey400, size: 14),
                  ],
                ),
                const SizedBox(height: 8),
                if (hasVehicle) ...[
                  Text(
                    profile.licensePlate.isNotEmpty ? profile.licensePlate : '\u2014',
                    style: AppTextStyles.h2(context).copyWith(
                      fontWeight: FontWeight.w900,
                      // Was blueGrey.shade900 \u2014 near-invisible on the dark
                      // surface; textPrimary flips with the theme.
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    profile.vehicleDisplay.isNotEmpty
                        ? profile.vehicleDisplay
                        : '\u2014',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ] else ...[
                  Text(
                    AppLocalizations.of(context).driverTapToAddVehicle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  Icons.electric_car,
                  color: Colors.pink.shade200,
                  size: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVehicleDialog(BuildContext context) {
    final makeCtrl = TextEditingController(text: profile.carMake);
    final modelCtrl = TextEditingController(text: profile.carModel);
    final colorCtrl = TextEditingController(text: profile.carColor);
    final plateCtrl = TextEditingController(text: profile.licensePlate);
    final yearCtrl = TextEditingController(text: profile.carYear);
    final isChange = profile.licensePlate.isNotEmpty;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isChange ? 'Change Vehicle' : 'Add Vehicle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isChange)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Enter new vehicle details from scratch',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ),
              TextField(
                controller: makeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Make',
                  hintText: 'e.g. Toyota',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: modelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Model',
                  hintText: 'e.g. Corolla',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: colorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Color',
                  hintText: 'e.g. White',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: plateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Plate Number',
                  hintText: 'e.g. ABC 1234',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yearCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Year',
                  hintText: 'e.g. 2024',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<DriverProfileCubit>().updateVehicle({
                'make': makeCtrl.text.trim(),
                'model': modelCtrl.text.trim(),
                'color': colorCtrl.text.trim(),
                'plateNumber': plateCtrl.text.trim(),
                'year': int.tryParse(yearCtrl.text.trim()) ?? 0,
              });
              Navigator.pop(ctx);
            },
            child: Text(isChange ? 'Save New Vehicle' : 'Save'),
          ),
        ],
      ),
    );
  }
}
