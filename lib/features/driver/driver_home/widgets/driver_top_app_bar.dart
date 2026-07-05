import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../driver_profile/cubit/driver_profile_cubit.dart';
import '../../driver_profile/cubit/driver_profile_state.dart';

class DriverTopAppBar extends StatelessWidget {
  final bool isOnline;

  const DriverTopAppBar({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is Authenticated ? authState.user : null;
    final displayName = user?.name ?? 'Driver';

    // Same source as the Profile screen (profile.profilePhotoUrl — the real
    // Cloudinary URL), not a local file path, so the avatar stays in sync
    // everywhere after an upload.
    final profileState = context.watch<DriverProfileCubit>().state;
    final photoUrl = switch (profileState) {
      DriverProfileLoaded(:final profile) => profile.profilePhotoUrl,
      DriverProfileUpdating(:final profile) => profile.profilePhotoUrl,
      _ => null,
    };

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.widthPct(16),
        vertical: context.heightPct(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: context.widthPct(18),
            backgroundColor: Colors.blueGrey.shade800,
            backgroundImage:
                photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null
                ? Text(
                    displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : 'D',
                    style: TextStyle(
                      color: Colors.amber.shade200,
                      fontSize: context.widthPct(18),
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          SizedBox(width: context.widthPct(12)),
          Expanded(
            child: Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h2(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: context.fontPct(22),
              ),
            ),
          ),
          if (isOnline)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.widthPct(12),
                vertical: context.heightPct(6),
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.widthPct(20)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.sensors,
                    color: AppColors.primary,
                    size: context.widthPct(14),
                  ),
                  SizedBox(width: context.widthPct(4)),
                  Text(
                    'ONLINE',
                    style: AppTextStyles.caption(context).copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          else
            Icon(Icons.sensors_off, color: AppColors.grey500),
        ],
      ),
    );
  }
}
