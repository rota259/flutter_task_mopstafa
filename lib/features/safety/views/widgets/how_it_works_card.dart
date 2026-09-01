part of '../safety_view.dart';

class _HowItWorksCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final steps = <(IconData?, FaIconData?, String)>[
      (Icons.touch_app_rounded, null, AppLocalizations.of(context).safetySosStep1),
      (Icons.my_location_rounded, null, AppLocalizations.of(context).safetySosStep2),
      (null, FontAwesomeIcons.whatsapp,
          AppLocalizations.of(context).safetySosStep3),
    ];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).safetyHowSosWorks,
            style: AppTextStyles.bodyLarge(context)
                .copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: context.heightPct(12)),
          for (final step in steps)
            Padding(
              padding: EdgeInsets.only(bottom: context.heightPct(10)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  step.$1 != null
                      ? Icon(step.$1, color: AppColors.primary, size: context.widthPct(18))
                      : FaIcon(step.$2, color: AppColors.primary, size: context.widthPct(18)),
                  SizedBox(width: context.widthPct(12)),
                  Expanded(
                    child: Text(
                      step.$3,
                      style: AppTextStyles.bodySmall(context)
                          .copyWith(color: AppColors.textSecondary, height: 1.4),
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

// ── Share trip status ──────────────────────────────────────────────────────
