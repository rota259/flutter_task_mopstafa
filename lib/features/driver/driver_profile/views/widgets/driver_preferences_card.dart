import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../../../../core/theme/locale_cubit.dart';
import '../../../../../core/theme/theme_cubit.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';

/// Dark-mode + language controls for the driver.
///
/// The driver has no Settings screen of its own — this card is the driver's
/// entry point for the same [ThemeCubit]/[LocaleCubit] the rider Settings
/// screen drives. Both roles live in one MaterialApp, so toggling here also
/// applies on the rider side (a single app-wide preference, by design).
class DriverPreferencesCard extends StatelessWidget {
  const DriverPreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) => _Tile(
              icon: Icons.dark_mode_outlined,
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
            builder: (context, locale) => _Tile(
              icon: Icons.language_outlined,
              title: l10n.settingsLanguage,
              onTap: () => _showLanguagePicker(context, locale),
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
            ),
          ),
        ],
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
            Text(
              AppLocalizations.of(context).settingsLanguage,
              style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold),
            ),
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
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 24),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyLarge(context).copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
