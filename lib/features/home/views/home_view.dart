import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../injection_container.dart';
import '../../map/data/repos/places_repo.dart';
import '../../map/domain/usecases/get_user_location_use_case.dart';
import '../../map/presentation/view/map_view.dart';
import '../../map/presentation/viewmodel/map_cubit.dart';
import '../../notifications/cubit/notifications_cubit.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import 'widgets/app_drawer.dart';
import 'widgets/where_to_sheet.dart';
import 'widgets/destination_sheet.dart';
import 'widgets/home_top_bar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final MapCubit _mapCubit;

  @override
  void initState() {
    super.initState();
    _mapCubit = MapCubit(
      getUserLocationUseCase: const GetUserLocationUseCase(),
      placesRepo: sl<PlacesRepo>(),
    )..initLocation();
    // Rider is authenticated by the time HomeView is reachable — safe to
    // fetch the bell badge count here (unlike at app startup).
    context.read<NotificationsCubit>().load();
    // Reload saved locations for the *current* user. HomeCubit is app-global
    // (lives across logins), so this guarantees a freshly signed-in account
    // sees its own saved places, not the previous user's.
    context.read<HomeCubit>().loadSavedLocations();
  }

  @override
  void dispose() {
    _mapCubit.close();
    super.dispose();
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
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading || state is HomeInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final HomeLoaded? loaded = state is HomeLoaded ? state : null;
        final dest = loaded?.selectedDestination;
        final bool hasDest = dest != null && dest.isNotEmpty;

        Widget bottomSheet = const WhereToSheet(key: ValueKey('where-to'));
        if (hasDest && loaded != null) {
          bottomSheet = DestinationSheet(
            key: const ValueKey('destination'),
            state: loaded,
          );
        }

        return BlocProvider.value(
          value: _mapCubit,
          child: Scaffold(
            key: _scaffoldKey,
            drawer: const AppDrawer(),
            body: Stack(
              children: [
                const Positioned.fill(child: MapView.embedded()),
                HomeTopBar(
                  scaffoldKey: _scaffoldKey,
                  onGpsTap: () => _onGpsTap(loaded?.currentLocationCoords),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  // Smooth cross-fade + slide between the "where to?" and
                  // fare-confirmation sheets instead of an instant swap.
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: bottomSheet,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
