part of '../safety_view.dart';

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
