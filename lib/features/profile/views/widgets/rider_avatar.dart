import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Single shared rendering of the rider's own avatar — no decorative frame,
/// backed by the real backend `photoUrl` (or an initials placeholder while
/// none is set). Used by the profile screen, settings screen and the home
/// drawer so the photo is always consistent everywhere it appears.
class RiderAvatar extends StatelessWidget {
  final String? photoUrl;
  final double radius;
  final bool isLoading;

  const RiderAvatar({
    super.key,
    required this.photoUrl,
    required this.radius,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.grey200,
            backgroundImage:
                hasPhoto ? CachedNetworkImageProvider(photoUrl!) : null,
            child: !hasPhoto
                ? Icon(Icons.person, size: radius, color: AppColors.grey500)
                : null,
          ),
          if (isLoading)
            CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white.withValues(alpha: 0.9),
              backgroundColor: Colors.black26,
            ),
        ],
      ),
    );
  }
}
