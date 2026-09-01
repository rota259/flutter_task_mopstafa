part of '../safety_view.dart';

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
