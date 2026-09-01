part of 'app_router.dart';

/// Driver-facing routes: home dispatch, active trip, history, earnings.
List<RouteBase> get _driverRoutes => [
      // ── Driver ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/driver/home',
        builder: (context, state) => BlocProvider<DriverDispatchCubit>(
          create: (_) =>
              DriverDispatchCubit(sl<DriverRepo>(), sl<SessionManager>())
                ..hydrateOnlineTime(),
          child: const DriverHomeView(),
        ),
      ),
      GoRoute(
        path: '/driver/dispatch',
        redirect: (_, _) => '/driver/home',
      ),
      // Active trip: heading-to-pickup → PIN start → in-progress → complete.
      GoRoute(
        path: '/driver/trip/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BlocProvider<driver_active.DriverTripCubit>(
            create: (_) => driver_active.DriverTripCubit(
              sl<TripRepo>(),
              sl<DriverRepo>(),
              sl<MapsRepo>(),
              id,
            )..start(),
            child: const driver_active_view.DriverTripScreen(),
          );
        },
      ),
      GoRoute(
        path: '/driver/trips',
        builder: (context, state) => const DriverTripHistoryView(),
      ),
      GoRoute(
        path: '/driver/earnings',
        builder: (context, state) => const DriverEarningsView(),
      ),
      GoRoute(
        path: '/driver/profile',
        builder: (context, state) => const DriverProfileView(),
      ),
      GoRoute(
        path: '/driver/payment',
        builder: (context, state) => const DriverPaymentView(),
      ),
];
