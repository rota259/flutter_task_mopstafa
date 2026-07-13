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
          Flexible(
            child: GestureDetector(
              onTap: () => scaffoldKey.currentState?.openDrawer(),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.widthPct(14),
                  vertical: context.heightPct(10),
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(context.widthPct(10)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: context.widthPct(20),
                    ),
                    SizedBox(width: context.widthPct(8)),
                    Flexible(
                      child: Text(
                        'Za2zo2a',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyLarge(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              final unread =
                  state is NotificationsLoaded ? state.unreadCount : 0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  MapFloatingButton(
                    icon: Icons.notifications_none_outlined,
                    onTap: () => context.push('/notifications'),
                  ),
                  if (unread > 0)
                    Positioned(
                      top: -context.heightPct(2),
                      right: -context.widthPct(2),
                      child: Container(
                        padding: EdgeInsets.all(context.widthPct(3)),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        constraints: BoxConstraints(
                          minWidth: context.widthPct(16),
                          minHeight: context.widthPct(16),
                        ),
                        child: Text(
                          unread > 9 ? '9+' : '$unread',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.fontPct(9),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(width: context.widthPct(8)),
          MapFloatingButton(icon: Icons.gps_fixed, onTap: onGpsTap),
          SizedBox(width: context.widthPct(8)),
          Flexible(
            child: GestureDetector(
              // "Call Emergency Contacts" per the drawer's Safety Center entry
              // of the same name — both open the same full safety hub (SOS,
              // Call 122, live location share, contacts, audio record).
              onTap: () => context.push('/safety'),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.widthPct(12),
                  vertical: context.heightPct(10),
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(context.widthPct(10)),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: AppColors.primary,
                      size: context.widthPct(18),
                    ),
                    SizedBox(width: context.widthPct(4)),
                    Flexible(
                      child: Text(
                        'Safety',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
