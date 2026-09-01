part of 'destination_sheet.dart';

/// The estimated-fare card with distance, the dominant element on the sheet.
class _FareCard extends StatelessWidget {
  final bool fareLoading;
  final double? fare;
  final double? distanceKm;
  const _FareCard({
    required this.fareLoading,
    required this.fare,
    required this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.widthPct(18),
        vertical: context.heightPct(16),
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(context.widthPct(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.bookingEstimatedFare,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.textSecondary)),
              SizedBox(height: context.heightPct(4)),
              if (fareLoading)
                SizedBox(
                  height: context.fontPct(30),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: AppColors.primary),
                    ),
                  ),
                )
              else if (fare != null)
                AnimatedFareText(
                  value: fare!,
                  style: TextStyle(
                    fontSize: context.fontPct(30),
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    height: 1.0,
                  ),
                )
              else
                Text('—',
                    style: TextStyle(
                      fontSize: context.fontPct(30),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                    )),
            ],
          ),
          if (distanceKm != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.route_outlined,
                    size: context.widthPct(16), color: AppColors.textSecondary),
                SizedBox(width: context.widthPct(4)),
                Text('${distanceKm!.toStringAsFixed(1)} km',
                    style: AppTextStyles.bodySmall(context)
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
        ],
      ),
    );
  }
}
