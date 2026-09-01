import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../notifications/cubit/notifications_cubit.dart';
import '../../../notifications/cubit/notifications_state.dart';
import '../../../profile/views/widgets/rider_avatar.dart';
import 'map_floating_button.dart';

part 'home_top_bar_parts.dart';

class HomeTopBar extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final VoidCallback onGpsTap;

  const HomeTopBar({
    super.key,
    required this.scaffoldKey,
    required this.onGpsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: context.heightPct(50),
      left: context.widthPct(16),
      right: context.widthPct(16),
      child: Row(
        children: [
          Flexible(child: _MenuButton(scaffoldKey: scaffoldKey)),
          const Spacer(),
          const _NotificationBell(),
          SizedBox(width: context.widthPct(8)),
          MapFloatingButton(icon: Icons.gps_fixed, onTap: onGpsTap),
          SizedBox(width: context.widthPct(8)),
          const Flexible(child: _SafetyButton()),
          SizedBox(width: context.widthPct(8)),
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final photoUrl =
                    state is Authenticated ? state.user.photoUrl : null;
                return RiderAvatar(photoUrl: photoUrl, radius: context.widthPct(18));
              },
            ),
          ),
        ],
      ),
    );
  }
}
