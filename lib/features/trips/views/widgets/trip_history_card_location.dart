part of 'trip_history_card.dart';

class _LocationText extends StatelessWidget {
  final String label;
  final String value;

  const _LocationText({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall(context)
              .copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              AppTextStyles.bodyMedium(context).copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
