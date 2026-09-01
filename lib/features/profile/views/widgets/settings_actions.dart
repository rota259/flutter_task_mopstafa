part of '../settings_view.dart';

/// Sign-out button, delete-account action and the app version footer.
class _AccountActions extends StatelessWidget {
  const _AccountActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.widthPct(24)),
          child: PressableScale(
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.grey100,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: context.heightPct(15)),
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
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.widthPct(24)),
          child: SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              icon: const Icon(Icons.delete_forever),
              style: TextButton.styleFrom(foregroundColor: AppColors.darkRed),
              onPressed: () => showDeleteAccountFlow(context),
              label: Text(l10n.settingsDeleteAccount),
            ),
          ),
        ),
        SizedBox(height: context.heightPct(24)),
        Text(
          l10n.settingsVersion('1.0.0', '1'),
          style: AppTextStyles.caption(context)
              .copyWith(color: AppColors.grey400, letterSpacing: 1.1),
        ),
      ],
    );
  }
}
