part of '../trip_details_view.dart';

/// Rounded shadow card wrapper used for each detail section.
class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(20)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

/// Icon + label + value row used in the status card.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: context.fontPct(16), color: AppColors.textSecondary),
        SizedBox(width: context.widthPct(8)),
        Text('$label:  ',
            style: AppTextStyles.bodyMedium(context)
                .copyWith(color: AppColors.textSecondary)),
        Expanded(
          child: Text(value,
              style: AppTextStyles.bodyMedium(context)
                  .copyWith(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}

/// Avatar + role + name (+ optional rating) for a trip participant.
class _Person extends StatelessWidget {
  final String role;
  final String name;
  final double? rating;

  const _Person({required this.role, required this.name, this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: context.widthPct(22),
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Icon(Icons.person, color: AppColors.primary),
        ),
        SizedBox(width: context.widthPct(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.textSecondary)),
              Text(name,
                  style: AppTextStyles.bodyLarge(context)
                      .copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        if (rating != null && rating! > 0)
          Row(
            children: [
              Icon(Icons.star,
                  color: AppColors.warning, size: context.fontPct(16)),
              SizedBox(width: context.widthPct(4)),
              Text(rating!.toStringAsFixed(1),
                  style: AppTextStyles.bodyMedium(context)
                      .copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
      ],
    );
  }
}
