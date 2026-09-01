part of 'role_card_widget.dart';

/// Rounded icon container that tints when its card is selected.
class _RoleIconBox extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  const _RoleIconBox({required this.icon, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: context.widthPct(52),
      height: context.widthPct(52),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.grey100,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
      ),
      child: Icon(
        icon,
        color: isSelected ? AppColors.primary : AppColors.grey500,
        size: context.widthPct(26),
      ),
    );
  }
}

/// Small coloured-dot + label badge (e.g. "ACTIVE PARTNER").
class _RoleBadge extends StatelessWidget {
  final String badge;
  final Color? badgeColor;
  const _RoleBadge({required this.badge, required this.badgeColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: context.widthPct(7),
          height: context.widthPct(7),
          decoration: BoxDecoration(
            color: badgeColor ?? AppColors.warning,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: context.widthPct(5)),
        Text(
          badge,
          style: AppTextStyles.caption(context).copyWith(
            color: badgeColor ?? AppColors.warning,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

/// Animated check badge shown on the selected card.
class _RoleCheck extends StatelessWidget {
  final bool isSelected;
  const _RoleCheck({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isSelected ? 1.0 : 0.0,
      child: Container(
        width: context.widthPct(24),
        height: context.widthPct(24),
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded,
            color: Colors.white, size: context.widthPct(14)),
      ),
    );
  }
}
