import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../features/map/domain/usecases/get_user_location_use_case.dart';
import '../../../../features/map/presentation/view/map_view.dart';
import '../../../../features/map/presentation/viewmodel/map_cubit.dart';
import '../../../../features/home/views/widgets/map_floating_button.dart';
import '../../../../injection_container.dart';
import '../../dispatch/driver_dispatch_cubit.dart';
import '../../dispatch/driver_dispatch_state.dart';
import '../../data/driver_repo.dart';
import '../../driver_profile/cubit/driver_profile_cubit.dart';
import '../widgets/driver_top_app_bar.dart';
import '../widgets/driver_stats_row.dart';
import '../widgets/driver_bonus_card.dart';
import '../widgets/driver_offline_button.dart';
import '../widgets/driver_available_trips.dart';
import '../widgets/driver_bottom_nav.dart';
import '../../safety/cubit/driver_safety_cubit.dart';

class DriverHomeView extends StatefulWidget {
  const DriverHomeView({super.key});

  @override
  State<DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<DriverHomeView>
    with WidgetsBindingObserver {
  late final MapCubit _mapCubit;

  int _totalTrips = 0;
  double _acceptanceRate = 0;
  bool _statsLoading = false;

  // Bumped to remount the bonus card so it re-fetches the real completed-trip
  // count (which the backend only increments on trip completion).
  int _bonusRefreshTick = 0;

  // Dedupe: state.blocked stays true across rebuilds, but the dialog should
  // only ever be open once at a time.
  bool _blockedDialogShowing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _mapCubit = MapCubit(getUserLocationUseCase: const GetUserLocationUseCase())
      ..initLocation();
    _fetchTodayStats();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DriverDispatchCubit>()
        ..restoreOnlineState()
        ..hydrateOnlineTime();
      // Loaded early (not just on the Profile tab) so the real photo/rating
      // are available for the top bar and anywhere else that reads them.
      context.read<DriverProfileCubit>().loadProfile();
      // Begin watching for a chat-safety identity demand (driver context only).
      context.read<DriverSafetyCubit>().start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapCubit.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<DriverDispatchCubit>();
    if (state == AppLifecycleState.resumed) {
      cubit.resume();
      _fetchTodayStats();
      if (mounted) setState(() => _bonusRefreshTick++);
    } else {
      cubit.pause();
    }
  }

  Future<void> _fetchTodayStats() async {
    if (_statsLoading) return;
    _statsLoading = true;
    final repo = sl<DriverRepo>();
    try {
      final stats = await repo.getStats();
      if (!mounted) return;
      setState(() {
        _totalTrips = stats.totalTrips;
        _acceptanceRate = stats.acceptanceRate;
      });
    } on ApiError {
      // best-effort
    } finally {
      _statsLoading = false;
    }
  }

  Future<void> _showBlockedDialog(BuildContext context) async {
    double balance = 0;
    try {
      balance = (await sl<DriverRepo>().getBalance()).platformBalance;
    } on ApiError {
      // best-effort — dialog still makes sense without the exact figure
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Recharge to Continue'),
        content: Text(
          'Your balance with the app is EGP ${balance.toStringAsFixed(2)}.\n\n'
          'Recharge to continue receiving requests.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              // On return (recharge screen only pops, never replaces via the
              // bottom nav), retry going online automatically — if the
              // recharge cleared the block, the driver is online with no
              // extra tap; if not, the dialog reopens with the fresh balance.
              context.push('/driver/payment').then((_) {
                if (mounted) context.read<DriverDispatchCubit>().goOnline();
              });
            },
            child: const Text('Pay Now'),
          ),
        ],
      ),
    );
    _blockedDialogShowing = false;
  }

  void _onGpsTap(LatLng? coords) {
    final target = coords ?? _mapCubit.lastLoadedState?.userLocation;
    if (target != null) {
      _mapCubit.moveToLocation(target);
    } else {
      _mapCubit.initLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverDispatchCubit, DriverDispatchState>(
      listener: (context, state) {
        if (state.acceptedTrip != null) {
          final id = state.acceptedTrip!.id;
          context.read<DriverDispatchCubit>().consumeAccepted();
          context.push('/driver/trip/$id').then((_) {
            _fetchTodayStats();
            if (mounted) setState(() => _bonusRefreshTick++);
          });
        }
        if (state.blocked) {
          if (!_blockedDialogShowing) {
            _blockedDialogShowing = true;
            _showBlockedDialog(context);
          }
          return; // dialog covers this event — skip the generic snackbar
        }
        if (state.message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        final isOnline = state.isOnline;
        final hasTrips = state.isOnline && state.trips.isNotEmpty;

        Widget body;
        if (hasTrips) {
          body = const DriverAvailableTrips();
        } else {
          body = BlocProvider.value(
            value: _mapCubit,
            child: _buildOfflineOrWaitingView(context, state, isOnline),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.grey100,
          body: body,
          bottomNavigationBar: const DriverBottomNav(activeIndex: 0),
        );
      },
    );
  }

  Widget _buildOfflineOrWaitingView(
    BuildContext context,
    DriverDispatchState state,
    bool isOnline,
  ) {
    return Stack(
      children: [
        const Positioned.fill(child: MapView.embedded()),
        Center(
          child: Container(
            width: context.widthPct(40),
            height: context.widthPct(40),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: context.widthPct(16),
                height: context.widthPct(16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                DriverTopAppBar(isOnline: isOnline),
                DriverStatsRow(
                  totalTrips: _totalTrips,
                  accumulatedOnlineToday: state.accumulatedOnlineToday,
                  onlineSince: state.onlineSince,
                  acceptanceRate: _acceptanceRate,
                ),
                SizedBox(height: context.heightPct(16)),
                DriverBonusCard(key: ValueKey(_bonusRefreshTick)),
                if (isOnline) ...[
                  SizedBox(height: context.heightPct(16)),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: context.widthPct(16)),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.local_taxi, color: Colors.white),
                        label: Text(
                          state.loadingTrips ? 'Checking…' : 'Available Trips',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(
                              vertical: context.heightPct(14)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: state.loadingTrips
                            ? null
                            : () =>
                                context.read<DriverDispatchCubit>().goOnline(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          bottom: context.heightPct(100),
          right: context.widthPct(16),
          child: MapFloatingButton(
            icon: Icons.gps_fixed,
            onTap: () => _onGpsTap(state.driverLocation),
          ),
        ),
        DriverOfflineButton(isOnline: isOnline),
      ],
    );
  }
}
