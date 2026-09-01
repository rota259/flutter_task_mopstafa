import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/home_cubit.dart';
import '../../cubit/home_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';

part 'where_to_sheet_parts.dart';

class WhereToSheet extends StatelessWidget {
  const WhereToSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(context.widthPct(24)),
          topRight: Radius.circular(context.widthPct(24)),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.widthPct(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: context.widthPct(40),
                  height: context.heightPct(4),
                  decoration: BoxDecoration(
                    color: AppColors.grey300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: context.heightPct(20)),
              Builder(builder: (context) {
                final authState = context.watch<AuthCubit>().state;
                final name = authState is Authenticated
                    ? authState.user.name.split(' ').first
                    : l10n.homeGuestName;
                return Text(l10n.homeGreeting(name), style: AppTextStyles.h3(context));
              }),
              SizedBox(height: context.heightPct(8)),
              Text(
                l10n.homeWhereToGo,
                style: AppTextStyles.bodyMedium(context),
              ),
              SizedBox(height: context.heightPct(20)),
              const _SearchBox(),
              SizedBox(height: context.heightPct(16)),
              const _SavedPlacesQuickAccess(),
            ],
          ),
        ),
      ),
    );
  }
}
