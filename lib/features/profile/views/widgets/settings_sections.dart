part of '../settings_view.dart';

/// Avatar, name and contact summary at the top of settings. Shares the
/// AuthCubit-backed user, so the photo stays in sync with profile/drawer.
class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthCubit>().state;
    final user = authState is Authenticated ? authState.user : null;
    return Column(
      children: [
        Center(
          child: PressableScale(
            onTap: () => context.push('/profile/edit'),
            child: RiderAvatar(photoUrl: user?.photoUrl, radius: context.widthPct(50)),
          ),
        ),
        SizedBox(height: context.heightPct(16)),
        Text(user?.name ?? l10n.fallbackUserName,
            style: AppTextStyles.h2(context).copyWith(fontWeight: FontWeight.bold)),
        if ((user?.email ?? '').isNotEmpty)
          Text(user!.email, style: AppTextStyles.bodySmall(context)),
        if ((user?.phone ?? '').isNotEmpty)
          Text(user!.phone, style: AppTextStyles.bodySmall(context)),
      ],
    );
  }
}

/// Dark-mode and language preferences card.
class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsCard(
      children: [
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => _SettingsTile(
            icon: Icons.dark_mode_outlined,
            iconColor: AppColors.primary,
            iconBg: AppColors.primary.withValues(alpha: 0.12),
            title: l10n.settingsDarkMode,
            trailing: Switch.adaptive(
              value: themeMode == ThemeMode.dark,
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
              onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.grey100, indent: context.widthPct(64)),
        BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) => _SettingsTile(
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
                Icon(Icons.chevron_right, color: AppColors.grey400, size: 20),
              ],
            ),
            onTap: () => _showLanguagePicker(context, locale),
          ),
        ),
      ],
    );
  }
}

/// Manage-saved-places card.
class _SavedLocationsCard extends StatelessWidget {
  const _SavedLocationsCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsCard(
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
    );
  }
}

/// Bottom sheet to switch between Arabic and English.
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
              style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: context.heightPct(8)),
          // Language names always render in their own script, in both locales.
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
