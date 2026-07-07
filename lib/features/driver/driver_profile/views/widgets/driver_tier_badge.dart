import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/utils/responsive.dart';
import '../../data/models/driver_model.dart';

/// Uber-Pro-style tier colors: blue (entry), gold, silver/platinum, diamond.
Color tierColor(String tier) {
  switch (tier.toLowerCase()) {
    case 'gold':
      return const Color(0xFFD4AF37);
    case 'platinum':
      return const Color(0xFF8E9AAF); // silver-platinum
    case 'diamond':
      return const Color(0xFF5FC9F3);
    case 'blue':
    default:
      return const Color(0xFF1E88E5);
  }
}

IconData tierIcon(String tier) {
  switch (tier.toLowerCase()) {
    case 'gold':
    case 'platinum':
    case 'diamond':
      return Icons.workspace_premium;
    default:
      return Icons.verified;
  }
}

String tierLabel(String tier) {
  if (tier.isEmpty) return 'Blue';
  return tier[0].toUpperCase() + tier.substring(1).toLowerCase();
}

/// Compact pill badge showing the driver's current tier, colored by tier.
class DriverTierBadge extends StatelessWidget {
  final String tier;
  final bool large;

  const DriverTierBadge({super.key, required this.tier, this.large = false});

  @override
  Widget build(BuildContext context) {
    final color = tierColor(tier);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 8,
        vertical: large ? 6 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(large ? 20 : 10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tierIcon(tier), size: large ? 16 : 12, color: color),
          SizedBox(width: large ? 6 : 4),
          Text(
            tierLabel(tier).toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: large ? 12 : 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Points progress toward the next tier + live rating/cancellation-rate
/// requirement checks (Uber-Pro style — either failing requirement blocks
/// holding Gold+, regardless of points).
class TierProgressCard extends StatelessWidget {
  final DriverModel profile;

  const TierProgressCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final status = profile.tierStatus;
    final color = tierColor(status.tier);
    final hasNext = status.nextTier != null;
    final target = status.points + status.pointsToNext;
    final progress = hasNext && target > 0
        ? (status.points / target).clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Driver Tier',
                style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold),
              ),
              DriverTierBadge(tier: status.tier, large: true),
            ],
          ),
          SizedBox(height: context.heightPct(12)),
          Text(
            hasNext
                ? '${status.points} pts · ${status.pointsToNext} to ${tierLabel(status.nextTier!)}'
                : '${status.points} pts · top tier reached',
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary),
          ),
          SizedBox(height: context.heightPct(8)),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.grey100,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          SizedBox(height: context.heightPct(16)),
          if (!status.requirementsMet)
            Container(
              margin: EdgeInsets.only(bottom: context.heightPct(12)),
              padding: EdgeInsets.all(context.widthPct(10)),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: AppColors.warning, size: 16),
                  SizedBox(width: context.widthPct(8)),
                  Expanded(
                    child: Text(
                      'Fix your requirements before the 1st of next month to '
                      'keep your ${tierLabel(status.tier)} tier.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: _RequirementRow(
                  label: 'Rating ≥ 4.5',
                  met: status.ratingOk,
                ),
              ),
              SizedBox(width: context.widthPct(12)),
              Expanded(
                child: _RequirementRow(
                  label: 'Cancel rate ≤ 10%',
                  met: status.cancellationOk,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final String label;
  final bool met;

  const _RequirementRow({required this.label, required this.met});

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.success : AppColors.error;
    return Row(
      children: [
        Icon(met ? Icons.check_circle : Icons.cancel, size: 14, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
