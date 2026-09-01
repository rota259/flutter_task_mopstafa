part of '../profile_view.dart';

/// Profile header: tappable avatar with a camera badge, name, rating and
/// the account-type caption.
class _ProfileHeader extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double rating;
  final bool isUploading;
  final VoidCallback onTapAvatar;

  const _ProfileHeader({
    required this.photoUrl,
    required this.name,
    required this.rating,
    required this.isUploading,
    required this.onTapAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: AppColors.background,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: context.heightPct(28),
        horizontal: context.widthPct(24),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onTapAvatar,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                RiderAvatar(
                  photoUrl: photoUrl,
                  radius: context.widthPct(46),
                  isLoading: isUploading,
                ),
                Positioned(
                  bottom: -context.heightPct(2),
                  right: -context.widthPct(4),
                  child: Container(
                    padding: EdgeInsets.all(context.widthPct(6)),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(Icons.camera_alt,
                        color: Colors.white, size: context.fontPct(14)),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.heightPct(20)),
          Text(name,
              style: AppTextStyles.h2(context)
                  .copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: context.heightPct(6)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, color: AppColors.warning, size: context.fontPct(16)),
              SizedBox(width: context.widthPct(4)),
              Text(
                rating.toStringAsFixed(1),
                style: AppTextStyles.bodyMedium(context).copyWith(
                    color: AppColors.warning, fontWeight: FontWeight.bold),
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
    );
  }
}
