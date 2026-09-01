part of '../profile_view.dart';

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
