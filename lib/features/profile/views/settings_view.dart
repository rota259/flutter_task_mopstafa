import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/locale_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../auth/views/widgets/delete_account_dialog.dart';
import 'widgets/rider_avatar.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.settingsTitle,
          style: AppTextStyles.h3(
            context,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: context.heightPct(20)),
            // ── Profile Section — same AuthCubit-backed source as the
            // profile screen and drawer, so the photo stays in sync.
            Builder(builder: (context) {
              final authState = context.watch<AuthCubit>().state;
              final user = authState is Authenticated ? authState.user : null;
              return Column(
                children: [
                  Center(
                    child: PressableScale(
                      onTap: () => context.push('/profile/edit'),
                      child: RiderAvatar(
                        photoUrl: user?.photoUrl,
                        radius: context.widthPct(50),
                      ),
                    ),
                  ),
                  SizedBox(height: context.heightPct(16)),
                  Text(user?.name ?? l10n.fallbackUserName,
                      style: AppTextStyles.h2(context)
                          .copyWith(fontWeight: FontWeight.bold)),
                  if ((user?.email ?? '').isNotEmpty)
                    Text(user!.email, style: AppTextStyles.bodySmall(context)),
                  if ((user?.phone ?? '').isNotEmpty)
                    Text(user!.phone, style: AppTextStyles.bodySmall(context)),
                ],
              );
            }),
            SizedBox(height: context.heightPct(30)),

            // ── Preferences Section
            _buildSectionHeader(context, l10n.settingsSectionPreferences),
            _SettingsCard(
              children: [
                BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    return _SettingsTile(
                      icon: Icons.dark_mode_outlined,
                      iconColor: AppColors.primary,
                      // Derived from brand crimson rather than a light-only
                      // pink literal, so the tint follows the active theme.
                      iconBg: AppColors.primary.withValues(alpha: 0.12),
                      title: l10n.settingsDarkMode,
                      trailing: Switch.adaptive(
                        value: themeMode == ThemeMode.dark,
                        activeThumbColor: AppColors.primary,
                        activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                        onChanged: (val) {
                          context.read<ThemeCubit>().toggleTheme();
                        },
                      ),
                    );
                  },
                ),
                Divider(height: 1, color: AppColors.grey100, indent: context.widthPct(64)),
                BlocBuilder<LocaleCubit, Locale>(
                  builder: (context, locale) {
                    return _SettingsTile(
                      icon: Icons.language_outlined,
                      iconColor: AppColors.primary,
                      iconBg: AppColors.primary.withValues(alpha: 0.12),
                      title: l10n.settingsLanguage,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            locale.languageCode == 'ar'
                                ? l10n.languageArabic
                                : l10n.languageEnglish,
                            style: AppTextStyles.bodySmall(context)
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          Icon(Icons.chevron_right,
                              color: AppColors.grey400, size: 20),
                        ],
                      ),
                      onTap: () => _showLanguagePicker(context, locale),
                    );
                  },
                ),
              ],
            ),
            // ── Saved Locations
            _buildSectionHeader(context, l10n.settingsSectionSavedLocations),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.place_outlined,
                  iconColor: AppColors.textSecondary,
                  iconBg: AppColors.grey100,
                  title: l10n.settingsManageSavedPlaces,
                  subtitle: l10n.settingsManageSavedPlacesSubtitle,
                  onTap: () => context.push('/saved-locations'),
                ),
              ],
            ),

            SizedBox(height: context.heightPct(32)),
            // ── Sign Out Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.widthPct(24)),
              child: PressableScale(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      // Was a light-only grey literal — unreadable in dark.
                      backgroundColor: AppColors.grey100,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        vertical: context.heightPct(15),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.widthPct(50)),
                      ),
                    ),
                    onPressed: () async {
                      await context.read<AuthCubit>().logout();
                      if (context.mounted) context.go('/login');
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout, color: AppColors.primary, size: 20),
                        SizedBox(width: context.widthPct(8)),
                        Text(
                          l10n.settingsSignOut,
                          style: AppTextStyles.bodyLarge(context).copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: context.heightPct(12)),
            // ── Delete account (permanent) ────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.widthPct(24)),
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  icon: const Icon(Icons.delete_forever),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.darkRed,
                  ),
                  onPressed: () => showDeleteAccountFlow(context),
                  label: Text(l10n.settingsDeleteAccount),
                ),
              ),
            ),
            SizedBox(height: context.heightPct(24)),
            Text(
              l10n.settingsVersion('1.0.0', '1'),
              style: AppTextStyles.caption(
                context,
              ).copyWith(color: AppColors.grey400, letterSpacing: 1.1),
            ),
            SizedBox(height: context.heightPct(32)),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, Locale current) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: context.heightPct(12)),
            Text(AppLocalizations.of(context).settingsLanguage,
                style: AppTextStyles.h3(context)
                    .copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: context.heightPct(8)),
            // Language names always render in their own script, in both
            // locales — that's the convention users expect in a picker.
            for (final opt in const [('ar', 'العربية'), ('en', 'English')])
              ListTile(
                title: Text(opt.$2, style: AppTextStyles.bodyLarge(context)),
                trailing: current.languageCode == opt.$1
                    ? Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  context.read<LocaleCubit>().setLocale(Locale(opt.$1));
                  Navigator.pop(sheetCtx);
                },
              ),
            SizedBox(height: context.heightPct(12)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(
        left: context.widthPct(24),
        right: context.widthPct(24),
        top: context.heightPct(20),
        bottom: context.heightPct(12),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: AppTextStyles.caption(context).copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}

/// Rounded shadow card grouping related settings tiles, matching the
/// card-based hierarchy used across profile/help/safety screens.
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(context.widthPct(18)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 4)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge(
          context,
        ).copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.bodySmall(context))
          : null,
      trailing:
          trailing ??
          Icon(Icons.chevron_right, color: AppColors.grey400, size: 20),
      onTap: onTap,
    );
  }
}
