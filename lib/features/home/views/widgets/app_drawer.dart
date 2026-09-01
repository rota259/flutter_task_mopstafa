import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/services/emergency_call_service.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../profile/views/widgets/rider_avatar.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          // ── Red Header
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final user = authState is Authenticated ? authState.user : null;
              final name = user?.name ?? l10n.fallbackUserName;
              final rating = user?.rating;

              return Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: context.heightPct(56),
                  bottom: context.heightPct(24),
                  left: context.widthPct(20),
                  right: context.widthPct(20),
                ),
                color: AppColors.primary,
                child: Row(
                  children: [
                    // Avatar — same source as the profile/settings screens
                    // (AuthCubit's user), so it stays in sync everywhere.
                    RiderAvatar(
                      photoUrl: user?.photoUrl,
                      radius: context.widthPct(28),
                    ),
                    SizedBox(width: context.widthPct(16)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: AppTextStyles.h3(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: context.heightPct(4)),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.white70,
                              size: context.fontPct(13),
                            ),
                            SizedBox(width: context.widthPct(2)),
                            Text(
                              rating != null
                                  ? l10n.homeRating(rating.toStringAsFixed(1))
                                  : '',
                              style: AppTextStyles.bodySmall(
                                context,
                              ).copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          // ── Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: context.heightPct(8)),
              children: [
                _DrawerItem(
                  icon: Icons.credit_card_outlined,
                  iconColor: AppColors.primary,
                  title: l10n.drawerPayments,
                  onTap: () => context.push('/payment'),
                ),
                _DrawerItem(
                  icon: Icons.notifications_none_outlined,
                  iconColor: AppColors.primary,
                  title: l10n.drawerNotifications,
                  onTap: () => context.push('/notifications'),
                ),
                _DrawerItem(
                  icon: Icons.person_outline,
                  iconColor: AppColors.primary,
                  title: l10n.drawerAccount,
                  onTap: () => context.push('/profile'),
                ),
                _DrawerItem(
                  icon: Icons.history,
                  iconColor: AppColors.primary,
                  title: l10n.drawerTripHistory,
                  onTap: () => context.push('/trips'),
                ),
                _DrawerItem(
                  icon: Icons.settings_outlined,
                  iconColor: AppColors.primary,
                  title: l10n.settingsTitle,
                  onTap: () => context.push('/settings'),
                ),
                _DrawerItem(
                  icon: Icons.swap_horiz,
                  iconColor: AppColors.primary,
                  title: l10n.drawerBecomeDriver,
                  onTap: () => context.push('/signup/driver'),
                ),
                _DrawerItem(
                  icon: Icons.help_outline,
                  iconColor: AppColors.primary,
                  title: l10n.drawerHelpSupport,
                  onTap: () => context.push('/help'),
                ),

                // ── Safety Center section
                Padding(
                  padding: EdgeInsets.only(
                    left: context.widthPct(20),
                    top: context.heightPct(20),
                    bottom: context.heightPct(8),
                  ),
                  child: Text(
                    l10n.drawerSafetyCenter,
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),

                // Safety header tile
                Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: context.widthPct(12),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(context.widthPct(16)),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.shield_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      l10n.drawerSafetyServices,
                      style: AppTextStyles.bodyLarge(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {},
                  ),
                ),

                SizedBox(height: context.heightPct(4)),

                // Sub-items
                _SubDrawerItem(
                  icon: Icons.contact_emergency_outlined,
                  title: l10n.drawerCallEmergencyContacts,
                  onTap: () => context.push('/safety'),
                ),
                _SubDrawerItem(
                  icon: Icons.emergency_outlined,
                  title: l10n.drawerCall122,
                  // Direct dial — skip the safety screen entirely. Shares the
                  // same tel: launch as the in-screen button
                  // (SafetyCubit.call122 delegates to the same service).
                  onTap: () => EmergencyCallService.call122(),
                ),
                _SubDrawerItem(
                  icon: Icons.support_agent_outlined,
                  title: l10n.drawerSafetySupport,
                  onTap: () => context.push('/safety'),
                ),

                SizedBox(height: context.heightPct(16)),

                // ── Earn with us banner
                Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: context.widthPct(12),
                  ),
                  padding: EdgeInsets.all(context.widthPct(14)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(context.widthPct(16)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.orange.shade700),
                      SizedBox(width: context.widthPct(10)),
                      Text(
                        l10n.drawerEarnWithUs,
                        style: AppTextStyles.bodyMedium(context).copyWith(
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: context.widthPct(8)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.widthPct(8),
                          vertical: context.heightPct(2),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade700,
                          borderRadius: BorderRadius.circular(
                            context.widthPct(4),
                          ),
                        ),
                        child: Text(
                          l10n.drawerNew,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.fontPct(10),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Footer: version + sign out
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(20),
              vertical: context.heightPct(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Za2zo2a v2.4.0',
                  style: AppTextStyles.bodySmall(
                    context,
                  ).copyWith(color: AppColors.textSecondary),
                ),
                PressableScale(
                  onTap: () async {
                    await context.read<AuthCubit>().logout();
                    if (context.mounted) context.go('/login');
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout,
                        color: AppColors.primary,
                        size: context.fontPct(16),
                      ),
                      SizedBox(width: context.widthPct(4)),
                      Text(
                        l10n.settingsSignOut,
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
      leading: Container(
        padding: EdgeInsets.all(context.widthPct(8)),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(context.widthPct(12)),
        ),
        child: Icon(icon, color: iconColor, size: context.widthPct(20)),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge(
          context,
        ).copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.grey400,
        size: context.widthPct(20),
      ),
      onTap: () {
        context.pop();
        onTap();
      },
    );
  }
}

class _SubDrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SubDrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.widthPct(28),
        vertical: 0,
      ),
      dense: true,
      leading: Icon(
        icon,
        size: context.widthPct(20),
        color: AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium(
          context,
        ).copyWith(color: AppColors.textPrimary),
      ),
      onTap: () {
        context.pop();
        onTap();
      },
    );
  }
}
