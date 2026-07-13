import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Single shared rendering of the rider's own avatar — no decorative frame,
/// backed by the real backend `photoUrl` (or an initials placeholder while
/// none is set). Used by the profile screen, settings screen and the home
/// drawer so the photo is always consistent everywhere it appears.
class RiderAvatar extends StatefulWidget {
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
  State<RiderAvatar> createState() => _RiderAvatarState();
}

class _RiderAvatarState extends State<RiderAvatar> {
  // Tracks the URL that actually failed to load, so a fresh/changed photoUrl
  // (e.g. after re-uploading) still gets a real attempt instead of being
  // stuck on the fallback icon forever.
  String? _failedUrl;

  @override
  Widget build(BuildContext context) {
    final photoUrl = widget.photoUrl;
    final radius = widget.radius;
    final hasPhoto =
        photoUrl != null && photoUrl.isNotEmpty && photoUrl != _failedUrl;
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
                hasPhoto ? CachedNetworkImageProvider(photoUrl) : null,
            onBackgroundImageError: hasPhoto
                ? (error, stackTrace) {
                    // A failed load must not update state during the current
                    // build/paint phase.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() => _failedUrl = photoUrl);
                    });
                  }
                : null,
            child: !hasPhoto
                ? Icon(Icons.person, size: radius, color: AppColors.grey500)
                : null,
          ),
          if (widget.isLoading)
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
