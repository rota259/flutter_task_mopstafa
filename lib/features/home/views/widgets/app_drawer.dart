import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/services/emergency_call_service.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../profile/views/widgets/rider_avatar.dart';

part 'app_drawer_header.dart';
part 'app_drawer_menu.dart';
part 'app_drawer_footer.dart';
part 'app_drawer_items.dart';
part 'app_drawer_sections.dart';

/// The rider navigation drawer: a red profile header, the menu list and a
/// version + sign-out footer.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: const [
          _DrawerHeader(),
          Expanded(child: _DrawerMenu()),
          _DrawerFooter(),
        ],
      ),
    );
  }
}
