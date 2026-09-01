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

class _SosCard extends StatelessWidget {
  final SafetyState state;
  const _SosCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(24)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE23030), Color(0xFFFF6B6B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(context.widthPct(16)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          _PulsingIcon(size: context.widthPct(64)),
          SizedBox(height: context.heightPct(12)),
          Text(
            AppLocalizations.of(context).safetySosTitle,
            style: TextStyle(
              color: Colors.white,
              fontSize: context.fontPct(22),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: context.heightPct(8)),
          Text(
            AppLocalizations.of(context).safetySosIntro,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: context.fontPct(13),
              height: 1.4,
            ),
          ),
          SizedBox(height: context.heightPct(20)),
          _SosHoldButton(
            busy: state.isSendingSos,
            onActivated: () => context.read<SafetyCubit>().sendSos(),
          ),
        ],
      ),
    );
  }
}

/// Slow "breathing" glow behind the SOS icon — purely decorative, signals
/// "this is live/armed" without being distracting.
class _PulsingIcon extends StatefulWidget {
  final double size;
  const _PulsingIcon({required this.size});

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: widget.size + (t * 16),
          height: widget.size + (t * 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15 - t * 0.08),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: child,
        );
      },
      child: Container(
        padding: EdgeInsets.all(widget.size * 0.28),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.emergency_share_rounded,
          color: Colors.white,
          size: widget.size * 0.45,
        ),
      ),
    );
  }
}

/// Real SOS pattern: hold for ~900ms with a visible fill-up ring so it can't
/// be triggered by an accidental tap, but still fires fast under panic.
class _SosHoldButton extends StatefulWidget {
  final bool busy;
  final VoidCallback onActivated;
  const _SosHoldButton({required this.busy, required this.onActivated});

  @override
  State<_SosHoldButton> createState() => _SosHoldButtonState();
}

class _SosHoldButtonState extends State<_SosHoldButton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Strong confirmation the SOS actually fired (hold-to-activate done).
        HapticFeedback.heavyImpact();
        widget.onActivated();
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: widget.busy ? null : (_) => _controller.forward(),
      onLongPressEnd: (_) {
        if (_controller.status != AnimationStatus.completed) {
          _controller.reverse();
        }
      },
      onLongPressCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.widthPct(32),
                  vertical: context.heightPct(14),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.widthPct(50)),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: widget.busy
                    ? SizedBox(
                        width: context.widthPct(18),
                        height: context.widthPct(18),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primary,
                        ),
                      )
                    : Text(
                        AppLocalizations.of(context).safetySosHold,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: context.fontPct(13),
                          letterSpacing: 1.1,
                        ),
                      ),
              ),
              if (_controller.value > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(context.widthPct(50)),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: _controller.value,
                          child: Container(
                            color: AppColors.darkRed.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ── Call 122 ──────────────────────────────────────────────────────────────

class _Call122Button extends StatelessWidget {
  final SafetyState state;
  const _Call122Button({required this.state});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: context.heightPct(16)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.widthPct(12)),
          ),
          elevation: 0,
        ),
        onPressed: () => context.read<SafetyCubit>().call122(),
        icon: Icon(Icons.local_phone_rounded, color: Colors.white),
        label: Text(
          AppLocalizations.of(context).safetyCall122,
          style: AppTextStyles.button(context).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

// ── How it works ────────────────────────────────────────────────────────

class _HowItWorksCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final steps = <(IconData?, FaIconData?, String)>[
      (Icons.touch_app_rounded, null, AppLocalizations.of(context).safetySosStep1),
      (Icons.my_location_rounded, null, AppLocalizations.of(context).safetySosStep2),
      (null, FontAwesomeIcons.whatsapp,
          AppLocalizations.of(context).safetySosStep3),
    ];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).safetyHowSosWorks,
            style: AppTextStyles.bodyLarge(context)
                .copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: context.heightPct(12)),
          for (final step in steps)
            Padding(
              padding: EdgeInsets.only(bottom: context.heightPct(10)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  step.$1 != null
                      ? Icon(step.$1, color: AppColors.primary, size: context.widthPct(18))
                      : FaIcon(step.$2, color: AppColors.primary, size: context.widthPct(18)),
                  SizedBox(width: context.widthPct(12)),
                  Expanded(
                    child: Text(
                      step.$3,
                      style: AppTextStyles.bodySmall(context)
                          .copyWith(color: AppColors.textSecondary, height: 1.4),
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

// ── Share trip status ──────────────────────────────────────────────────────

class _ShareTripStatusCard extends StatelessWidget {
  final SafetyState state;
  const _ShareTripStatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final sharing = state.isLiveSharing;
    return Container(
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: sharing
            ? AppColors.primary.withValues(alpha: 0.06)
            : AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        border: sharing
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(8)),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              sharing ? Icons.share_location_outlined : Icons.share_location,
              color: AppColors.primary,
              size: context.widthPct(22),
            ),
          ),
          SizedBox(width: context.widthPct(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sharing ? AppLocalizations.of(context).safetyLiveSharingActive : AppLocalizations.of(context).safetyShareTripStatus,
                  style: AppTextStyles.bodyLarge(context)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: context.heightPct(4)),
                Text(
                  sharing
                      ? AppLocalizations.of(context).safetyLiveSharingActiveSub
                      : AppLocalizations.of(context).safetyShareTripStatusSub,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: context.heightPct(14)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          sharing ? AppColors.error : AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.widthPct(50)),
                      ),
                      padding: EdgeInsets.symmetric(vertical: context.heightPct(14)),
                      elevation: 0,
                    ),
                    onPressed: state.isLiveShareBusy
                        ? null
                        : () => sharing
                            ? context.read<SafetyCubit>().stopLiveShare()
                            : context.read<SafetyCubit>().startLiveShare(),
                    child: state.isLiveShareBusy
                        ? SizedBox(
                            width: context.widthPct(18),
                            height: context.widthPct(18),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            sharing ? AppLocalizations.of(context).safetyStopSharing : AppLocalizations.of(context).safetyShareWithFamily,
                            style: AppTextStyles.button(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

// ── Contacts ────────────────────────────────────────────────────────────

class _ContactsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppLocalizations.of(context).safetyEmergencyContacts,
          style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold),
        ),
        GestureDetector(
          onTap: () => showAddContactOptions(context),
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, color: AppColors.primary, size: context.fontPct(16)),
              SizedBox(width: context.widthPct(4)),
              Text(
                AppLocalizations.of(context).safetyAddNew,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyContactsHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(20)),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        border: Border.all(color: AppColors.grey200, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Icon(Icons.people_outline, color: AppColors.grey400, size: context.widthPct(28)),
          SizedBox(height: context.heightPct(8)),
          Text(
            AppLocalizations.of(context).safetyNoContacts,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final EmergencyContactModel contact;
  final bool busy;
  const _ContactTile({required this.contact, required this.busy});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).safetyRemoveContactTitle),
        content: Text(AppLocalizations.of(context).safetyRemoveContactMsg(contact.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(context).actionCancel)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context).safetyRemove),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<SafetyCubit>().deleteContact(contact);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.heightPct(10)),
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(10)),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_outline, color: AppColors.primary, size: context.widthPct(20)),
          ),
          SizedBox(width: context.widthPct(14)),
          Expanded(
            child: GestureDetector(
              onTap: () => showEmergencyContactDialog(context, existing: contact),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name, style: AppTextStyles.bodyLarge(context).copyWith(fontWeight: FontWeight.bold)),
                  Text(
                    '${contact.relation} • ${contact.phone}',
                    style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).safetySendWhatsapp,
            icon: const FaIcon(FontAwesomeIcons.whatsapp, color: _whatsappGreen, size: 20),
            onPressed: busy
                ? null
                : () => context.read<SafetyCubit>().shareLocationWith(contact),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).safetyCall,
            icon: Icon(Icons.phone_outlined, color: AppColors.primary),
            onPressed: () => context.read<SafetyCubit>().callContact(contact),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).safetyRemove,
            icon: Icon(Icons.delete_outline, color: AppColors.grey400),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }
}

// ── Bottom info cards (unchanged placeholders) ─────────────────────────────

class _BottomCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BottomCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(context.widthPct(16)),
        decoration: BoxDecoration(
          color: AppColors.grey50,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
          border: Border.all(color: AppColors.grey200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(context.widthPct(8)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.widthPct(8)),
              ),
              child: Icon(icon, color: AppColors.primary, size: context.widthPct(20)),
            ),
            SizedBox(height: context.heightPct(8)),
            Text(title, style: AppTextStyles.bodyMedium(context).copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: context.heightPct(2)),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Safety resources (new — dummy content, no backend yet) ────────────────

class _SafetyResourcesSection extends StatelessWidget {
  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final ok = await launchUrl(uri);
      if (!ok) throw Exception('launch returned false');
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).safetyCouldNotOpenLink)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).safetyResources,
          style: AppTextStyles.bodySmall(context).copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        SizedBox(height: context.heightPct(12)),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(context.widthPct(12)),
          ),
          child: Column(
            children: [
              _ResourceRow(
                icon: Icons.support_agent_outlined,
                title: AppLocalizations.of(context).safetyReportComplaint,
                // TODO: replace with the real complaints/report hotline number.
                subtitle: AppLocalizations.of(context).safetyHotline,
                showDivider: true,
                onTap: () => _launch(context, Uri(scheme: 'tel', path: '19970')),
              ),
              _ResourceRow(
                icon: Icons.policy_outlined,
                title: AppLocalizations.of(context).safetyPolicy,
                // TODO: replace with the real safety policy URL.
                subtitle: 'za2zo2a.app/safety-policy',
                showDivider: true,
                onTap: () => _launch(
                  context,
                  Uri.parse('https://za2zo2a.app/safety-policy'),
                ),
              ),
              _ResourceRow(
                icon: Icons.verified_user_outlined,
                title: AppLocalizations.of(context).safetyInsurance,
                // TODO: replace with the real insurance info URL.
                subtitle: 'za2zo2a.app/insurance',
                showDivider: false,
                onTap: () =>
                    _launch(context, Uri.parse('https://za2zo2a.app/insurance')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Same icon/title/subtitle/chevron row style used across the app's
/// info/settings lists (profile, help & support) — kept local to this file
/// to avoid coupling the safety feature to profile/.
class _ResourceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showDivider;
  final VoidCallback onTap;

  const _ResourceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.showDivider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.widthPct(12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(16),
              vertical: context.heightPct(14),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(context.widthPct(8)),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: context.widthPct(18)),
                ),
                SizedBox(width: context.widthPct(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: context.heightPct(2)),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall(context)
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.grey400, size: context.widthPct(20)),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: AppColors.grey100, indent: context.widthPct(52)),
      ],
    );
  }
}
