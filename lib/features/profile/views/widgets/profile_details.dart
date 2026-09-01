part of '../profile_view.dart';

/// The two stat cards (total trips, rating) below the header.
class _StatsRow extends StatelessWidget {
  final int totalTrips;
  final double rating;
  const _StatsRow({required this.totalTrips, required this.rating});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.directions_car,
              label: l10n.profileTotalTrips,
              value: '$totalTrips',
              unit: '',
            ),
          ),
          SizedBox(width: context.widthPct(16)),
          Expanded(
            child: _StatCard(
              icon: Icons.star,
              label: l10n.profileRating,
              value: rating.toStringAsFixed(1),
              unit: '★',
            ),
          ),
        ],
      ),
    );
  }
}

/// The "personal information" card: name, email and phone rows.
class _PersonalInfo extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  const _PersonalInfo({
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
          child: Text(
            l10n.profileSectionPersonal,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        Container(
          margin: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(context.widthPct(12)),
          ),
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.person_outline,
                label: l10n.authFullName,
                value: name,
                showDivider: true,
                showCheck: false,
                onTap: () => context.push('/profile/edit'),
              ),
              _InfoRow(
                icon: Icons.mail_outline,
                label: l10n.profileEmail,
                value: email,
                showDivider: true,
                showCheck: true,
                onTap: () => context.push('/profile/edit'),
              ),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: l10n.profilePhone,
                value: phone,
                showDivider: false,
                showCheck: true,
                onTap: () => context.push('/profile/edit'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
