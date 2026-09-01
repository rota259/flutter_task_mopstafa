import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/responsive.dart';
import '../cubit/safety_cubit.dart';
import '../cubit/safety_state.dart';
import '../data/models/emergency_contact_model.dart';
import 'widgets/contact_picker.dart';
import 'widgets/emergency_contact_dialog.dart';
import 'widgets/voice_recorder_sheet.dart';

part 'widgets/sos_card.dart';
part 'widgets/pulsing_icon.dart';
part 'widgets/sos_hold_button.dart';
part 'widgets/call122_button.dart';
part 'widgets/how_it_works_card.dart';
part 'widgets/share_trip_status_card.dart';
part 'widgets/contacts_section.dart';
part 'widgets/safety_bottom_card.dart';
part 'widgets/safety_resources_section.dart';

const _whatsappGreen = Color(0xFF25D366);

class SafetyView extends StatefulWidget {
  const SafetyView({super.key});

  @override
  State<SafetyView> createState() => _SafetyViewState();
}

class _SafetyViewState extends State<SafetyView> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SafetyCubit, SafetyState>(
      listener: (context, state) {
        if (state.notice != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.notice!),
                backgroundColor:
                    state.noticeIsError ? AppColors.error : AppColors.success,
              ),
            );
          context.read<SafetyCubit>().dismissNotice();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.primary),
              onPressed: () => context.pop(),
            ),
            title: Text(AppLocalizations.of(context).safetyTitle, style: AppTextStyles.h2(context)),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              context.widthPct(16),
              context.heightPct(8),
              context.widthPct(16),
              context.heightPct(40),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SosCard(state: state),
                SizedBox(height: context.heightPct(14)),
                _Call122Button(state: state),
                SizedBox(height: context.heightPct(20)),
                _HowItWorksCard(),
                SizedBox(height: context.heightPct(20)),
                _ShareTripStatusCard(state: state),
                SizedBox(height: context.heightPct(24)),
                _ContactsHeader(),
                SizedBox(height: context.heightPct(12)),
                if (state.contacts.isEmpty)
                  _EmptyContactsHint()
                else
                  ...state.contacts.map(
                    (c) => _ContactTile(contact: c, busy: state.isSendingSos),
                  ),
                SizedBox(height: context.heightPct(24)),
                Text(
                  AppLocalizations.of(context).safetyQuickActions,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: context.heightPct(12)),
                Row(
                  children: [
                    Expanded(
                      child: _BottomCard(
                        icon: Icons.shield_outlined,
                        title: AppLocalizations.of(context).safetyCenterTitle,
                        subtitle: AppLocalizations.of(context).safetyCenterSub,
                        onTap: () {},
                      ),
                    ),
                    SizedBox(width: context.widthPct(12)),
                    Expanded(
                      child: _BottomCard(
                        icon: Icons.mic_outlined,
                        title: AppLocalizations.of(context).safetyAudioRecord,
                        subtitle: AppLocalizations.of(context).safetyAudioRecordSub,
                        onTap: () => showVoiceRecorderSheet(context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.heightPct(24)),
                _SafetyResourcesSection(),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── SOS card ──────────────────────────────────────────────────────────────
