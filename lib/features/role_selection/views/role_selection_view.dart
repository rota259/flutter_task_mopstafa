import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../cubit/role_selection_cubit.dart';
import '../cubit/role_selection_state.dart';
import '../widgets/role_card_widget.dart';

part 'role_selection_parts.dart';

class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RoleSelectionCubit(),
      child: const _RoleSelectionBody(),
    );
  }
}

class _RoleSelectionBody extends StatelessWidget {
  const _RoleSelectionBody();

  @override
  Widget build(BuildContext context) {
    final double screenWidth = context.screenWidth;
    final bool isTablet = screenWidth >= 600;

    return Scaffold(
      backgroundColor: AppColors.grey100,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 480 : double.infinity,
            ),
            child: Column(
              children: [
                // ── Header ──────────────────────────────────────────────
                const _RoleHeader(),

                // ── Hero banner ──────────────────────────────────────────
                const _RoleHeroBanner(),

                // ── Cards ────────────────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.widthPct(20),
                      vertical: context.heightPct(16),
                    ),
                    child: BlocBuilder<RoleSelectionCubit, RoleSelectionState>(
                      builder: (context, state) {
                        return Column(
                          children: [
                            RoleCardWidget(
                              role: UserRole.driver,
                              selectedRole: state.selectedRole,
                              icon: Icons.directions_car_rounded,
                              label: AppLocalizations.of(context).roleDriver,
                              subtitle: AppLocalizations.of(context).roleDriverSub,
                              badge: AppLocalizations.of(context).roleActivePartner,
                              badgeColor: AppColors.warning,
                              onTap: () => context
                                  .read<RoleSelectionCubit>()
                                  .selectRole(UserRole.driver),
                            ),
                            SizedBox(height: context.heightPct(14)),
                            RoleCardWidget(
                              role: UserRole.rider,
                              selectedRole: state.selectedRole,
                              icon: Icons.person_outline_rounded,
                              label: AppLocalizations.of(context).roleRider,
                              subtitle: AppLocalizations.of(context).roleRiderSub,
                              onTap: () => context
                                  .read<RoleSelectionCubit>()
                                  .selectRole(UserRole.rider),
                            ),
                            SizedBox(height: context.heightPct(28)),

                            // ── Continue button ───────────────────────────
                            _RoleContinueButton(role: state.selectedRole),
                            SizedBox(height: context.heightPct(12)),
                            Text(
                              AppLocalizations.of(context).roleTerms,
                              style: AppTextStyles.caption(
                                context,
                              ).copyWith(letterSpacing: 0.4),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: context.heightPct(8)),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
