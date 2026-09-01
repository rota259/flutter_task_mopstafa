import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/network/api_endpoints.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_cubit.dart';
import 'core/theme/locale_cubit.dart';
import 'l10n/app_localizations.dart';
import 'injection_container.dart' as di;
import 'injection_container.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/data/repos/auth_repo.dart';
import 'core/services/local_cache.dart';
import 'core/services/session_manager.dart';
import 'features/home/cubit/home_cubit.dart';
import 'features/notifications/data/notifications_repo.dart';
import 'features/notifications/cubit/notifications_cubit.dart';
import 'features/trips/data/repos/trips_repo.dart';
import 'features/trips/cubit/trips_cubit.dart';
import 'features/driver/driver_earnings/data/repos/driver_earnings_repo.dart';
import 'features/driver/driver_earnings/cubit/driver_earnings_cubit.dart';
import 'features/driver/driver_profile/data/repos/profile_repository.dart';
import 'features/driver/driver_profile/cubit/driver_profile_cubit.dart';
import 'features/driver/safety/cubit/driver_safety_cubit.dart';
import 'features/driver/safety/data/safety_check_repo.dart';
import 'features/driver/safety/views/driver_safety_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    debugPrint('Flutter error: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Platform error: $error');
    return true;
  };

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init skipped/failed: $e');
  }

  await di.init();

  debugPrint('[startup] Resolved BASE_URL: ${ApiEndpoints.baseUrl}');

  // Startup connectivity check against GET /health (best-effort, non-blocking).
  unawaited(_healthCheck());

  // On any 401, th e interceptor already cleared the session; bounce to login.
  DioClient.onUnauthorized = () {
    AppRouter.router.go('/login');
  };

  runApp(const MyApp());
}

Future<void> _healthCheck() async {
  try {
    await sl<DioClient>().dio.get(ApiEndpoints.health);
    debugPrint('Health check: backend reachable');
  } catch (e) {
    debugPrint('Health check failed (backend may be down): $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); 

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) =>
              AuthCubit(sl<AuthRepo>(), sl<SessionManager>())
                ..tryRestoreSession(),
        ),
        BlocProvider<HomeCubit>(create: (_) => sl<HomeCubit>()),
        // NOT eagerly loaded here: this provider exists before login, and
        // /api/notifications is an authenticated route — firing it pre-auth
        // would 401 and bounce the app to /login off the splash screen.
        // HomeView triggers the first load() once the rider is authenticated.
        BlocProvider<NotificationsCubit>(
          create: (_) => NotificationsCubit(sl<NotificationsRepo>()),
        ),
        BlocProvider<TripsCubit>(
          create: (_) => TripsCubit(sl<TripsRepo>(), sl<LocalCache>()),
        ),
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(sl<SessionManager>())..hydrate(),
        ),
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(sl<SessionManager>())..hydrate(),
        ),
        BlocProvider<DriverEarningsCubit>(
          create: (_) => DriverEarningsCubit(sl<DriverEarningsRepo>()),
        ),
        BlocProvider<DriverProfileCubit>(
          create: (_) => DriverProfileCubit(sl<ProfileRepository>()),
        ),
        // Global so the mandatory chat-safety selfie gate can overlay ANY
        // screen. Idle until a driver screen calls start().
        BlocProvider<DriverSafetyCubit>(
          create: (_) => DriverSafetyCubit(sl<SafetyCheckRepo>()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          final locale = context.watch<LocaleCubit>().state;
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: AppStrings.appName,
            themeMode: themeMode,
            // Arabic-first market (Egypt) with English fallback; RTL is handled
            // automatically by MaterialApp based on the active locale.
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              primaryColor: AppColors.primary,
              scaffoldBackgroundColor: Colors.white,
              appBarTheme: const AppBarTheme(
                elevation: 0,
                backgroundColor: Colors.white,
                iconTheme: IconThemeData(color: Colors.black),
              ),
            ),
            darkTheme: ThemeData.dark().copyWith(
              primaryColor: AppColors.primary,
              scaffoldBackgroundColor: const Color(0xFF121212),
              appBarTheme: const AppBarTheme(
                elevation: 0,
                backgroundColor: Color(0xFF121212),
                iconTheme: IconThemeData(color: Colors.white),
              ),
            ),
            routerConfig: AppRouter.router,
            // Overlays the mandatory driver safety-check gate above every
            // route. Transparent unless a chat-safety selfie is being demanded.
            builder: (context, child) =>
                DriverSafetyGate(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}
