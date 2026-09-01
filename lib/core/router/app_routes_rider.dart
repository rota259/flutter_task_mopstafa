part of 'app_router.dart';

/// Rider-facing routes: auth, trip flow, saved places and the bottom-nav shell.
List<RouteBase> get _riderRoutes => [
      GoRoute(path: '/', builder: (context, state) => const SplashView()),
      GoRoute(path: '/splash', builder: (context, state) => const SplashView()),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionView(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginView()),
      GoRoute(path: '/signup', builder: (context, state) => const SignupView()),
      GoRoute(
        path: '/signup/driver',
        builder: (context, state) => const DriverSignupView(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) => VerifyOtpView(
          args: state.extra as OtpArgs,
        ),
      ),

      // ── Rider live trip tracking (after requesting a trip) ────────────────
      GoRoute(
        path: '/trip/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BlocProvider<TripTrackingCubit>(
            create: (_) =>
                TripTrackingCubit(sl<TripRepo>(), sl<DriverRepo>(), id)
                  ..start(),
            child: const TripTrackingScreen(),
          );
        },
      ),
      GoRoute(
        path: '/home/search/:type',
        builder: (context, state) => SearchLocationView(
          locationType: state.pathParameters['type'] ?? 'destination',
        ),
      ),
      GoRoute(
        path: '/home/pick-on-map',
        builder: (context, state) => const PickOnMapView(),
      ),
      GoRoute(
        path: '/saved-locations',
        builder: (context, state) => const ManageSavedLocationsView(),
      ),

      // ── Trip history details (rider & driver) ─────────────────────────────
      GoRoute(
        path: '/trip-details/:id',
        builder: (context, state) => TripDetailsView(
          tripId: state.pathParameters['id']!,
          initialTrip: state.extra is TripModel ? state.extra as TripModel : null,
        ),
      ),

      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsView(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileView(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsView(),
      ),
      GoRoute(
        path: '/help',
        builder: (context, state) => const HelpSupportView(),
      ),
      GoRoute(
        path: '/safety',
        builder: (context, state) => BlocProvider<SafetyCubit>(
          create: (_) => sl<SafetyCubit>()..loadContacts(),
          child: const SafetyView(),
        ),
      ),

      // ── Rider bottom-nav shell ────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trips',
                builder: (context, state) => const TripHistoryView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/payment',
                builder: (context, state) => const PaymentView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),
];
