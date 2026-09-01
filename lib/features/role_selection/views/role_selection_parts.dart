part of 'role_selection_view.dart';

/// Top bar: brand name and a close button back to login.
class _RoleHeader extends StatelessWidget {
  const _RoleHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.widthPct(20),
        vertical: context.heightPct(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Za2zo2a',
            style: AppTextStyles.h3(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: context.fontPct(17),
            ),
          ),
          GestureDetector(
            onTap: () => context.go('/login'),
            child: Container(
              width: context.widthPct(32),
              height: context.widthPct(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.grey200,
              ),
              child: Icon(Icons.close_rounded,
                  size: context.widthPct(16), color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gradient hero banner with the "choose your role" title and subtitle.
class _RoleHeroBanner extends StatelessWidget {
  const _RoleHeroBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      height: context.heightPct(130),
      margin: EdgeInsets.symmetric(horizontal: context.widthPct(20)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.widthPct(14)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.grey400, AppColors.grey300],
        ),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(context.widthPct(14)),
            child: Opacity(
              opacity: 0.12,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Colors.black, Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.widthPct(20),
              vertical: context.heightPct(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.roleChooseTitle,
                  style: AppTextStyles.h2(context).copyWith(
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black38,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.heightPct(6)),
                Text(
                  l10n.roleChooseSub,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The primary continue button that routes by the selected role.
class _RoleContinueButton extends StatelessWidget {
  final UserRole role;
  const _RoleContinueButton({required this.role});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: SizedBox(
        width: double.infinity,
        height: context.heightPct(52),
        child: ElevatedButton(
          onPressed: () => context.go(
            role == UserRole.driver ? '/driver/home' : '/home',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.widthPct(50)),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(AppLocalizations.of(context).actionContinue,
                  style: AppTextStyles.button(context)),
              SizedBox(width: context.widthPct(8)),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
