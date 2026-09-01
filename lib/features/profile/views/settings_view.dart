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

part 'widgets/settings_tiles.dart';
part 'widgets/settings_sections.dart';
part 'widgets/settings_actions.dart';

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
          style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: context.heightPct(20)),
            const _ProfileSummary(),
            SizedBox(height: context.heightPct(30)),
            _SectionHeader(title: l10n.settingsSectionPreferences),
            const _PreferencesCard(),
            _SectionHeader(title: l10n.settingsSectionSavedLocations),
            const _SavedLocationsCard(),
            SizedBox(height: context.heightPct(32)),
            const _AccountActions(),
            SizedBox(height: context.heightPct(32)),
          ],
        ),
      ),
    );
  }
}
