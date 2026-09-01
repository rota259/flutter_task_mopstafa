part of '../safety_view.dart';

class _ShareTripStatusCard extends StatelessWidget {
  final SafetyState state;
  const _ShareTripStatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final sharing = state.isLiveSharing;
    return Container(
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: sharing
            ? AppColors.primary.withValues(alpha: 0.06)
            : AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        border: sharing
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(8)),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              sharing ? Icons.share_location_outlined : Icons.share_location,
              color: AppColors.primary,
              size: context.widthPct(22),
            ),
          ),
          SizedBox(width: context.widthPct(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sharing ? AppLocalizations.of(context).safetyLiveSharingActive : AppLocalizations.of(context).safetyShareTripStatus,
                  style: AppTextStyles.bodyLarge(context)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: context.heightPct(4)),
                Text(
                  sharing
                      ? AppLocalizations.of(context).safetyLiveSharingActiveSub
                      : AppLocalizations.of(context).safetyShareTripStatusSub,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: context.heightPct(14)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          sharing ? AppColors.error : AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.widthPct(50)),
                      ),
                      padding: EdgeInsets.symmetric(vertical: context.heightPct(14)),
                      elevation: 0,
                    ),
                    onPressed: state.isLiveShareBusy
                        ? null
                        : () => sharing
                            ? context.read<SafetyCubit>().stopLiveShare()
                            : context.read<SafetyCubit>().startLiveShare(),
                    child: state.isLiveShareBusy
                        ? SizedBox(
                            width: context.widthPct(18),
                            height: context.widthPct(18),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            sharing ? AppLocalizations.of(context).safetyStopSharing : AppLocalizations.of(context).safetyShareWithFamily,
                            style: AppTextStyles.button(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

// ── Contacts ────────────────────────────────────────────────────────────
