import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/shimmer_skeleton.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';
import 'widgets/notif_card.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<NotificationsCubit>();
    cubit.load().then((_) {
      if (mounted) cubit.markAllAsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.grey50,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.widthPct(20),
                vertical: context.heightPct(16),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Icon(Icons.arrow_back,
                        color: AppColors.primary, size: context.widthPct(24)),
                  ),
                  SizedBox(width: context.widthPct(12)),
                  Text(
                    l10n.notifInbox,
                    style: AppTextStyles.h1(context).copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.heightPct(8)),
            Expanded(
              child: BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) {
                  if (state is NotificationsLoading || state is NotificationsInitial) {
                    return const SkeletonList(itemCount: 6);
                  }
                  if (state is NotificationsError) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(context.widthPct(24)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.message,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium(context)
                                    .copyWith(color: AppColors.textSecondary)),
                            SizedBox(height: context.heightPct(12)),
                            TextButton(
                              onPressed: () => context.read<NotificationsCubit>().load(),
                              child: Text(l10n.actionRetry),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final loaded = state as NotificationsLoaded;
                  if (loaded.notifications.isEmpty) {
                    return EmptyState(
                      icon: Icons.notifications_none_outlined,
                      title: l10n.notifEmptyTitle,
                      message: l10n.notifEmptyMessage,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<NotificationsCubit>().load(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: context.widthPct(16)),
                      itemCount: loaded.notifications.length,
                      itemBuilder: (context, index) =>
                          NotifCard(notif: loaded.notifications[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
