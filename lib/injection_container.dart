import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:za2zo2a/features/map/data/repos/places_repo.dart';
import 'package:za2zo2a/features/profile/data/profile_repo.dart';
import 'package:za2zo2a/features/safety/data/repos/emergency_contacts_repo.dart';
import 'package:za2zo2a/features/safety/data/repos/live_share_repo.dart';
import 'package:za2zo2a/features/wallet/data/wallet_repo.dart';

import 'core/network/dio_client.dart';
import 'core/services/local_cache.dart';
import 'core/services/session_manager.dart';
import 'core/services/trip_socket_service.dart';
import 'features/chat/data/chat_repo.dart';
import 'features/driver/safety/data/safety_check_repo.dart';
import 'features/auth/data/repos/auth_repo.dart';
import 'features/driver/data/driver_repo.dart';
import 'features/driver/driver_earnings/data/repos/driver_earnings_repo.dart';
import 'features/driver/driver_profile/data/repos/profile_repository.dart';
import 'features/driver/driver_profile/data/services/profile_api_service.dart';
import 'features/home/data/datasources/nominatim_remote_datasource.dart';
import 'features/home/data/repositories/nominatim_repository_impl.dart';
import 'features/home/domain/repositories/places_repository.dart';
import 'features/home/domain/usecases/get_user_location_usecase.dart';
import 'features/home/domain/usecases/search_places_usecase.dart';
import 'features/home/cubit/home_cubit.dart';
import 'features/notifications/data/notifications_repo.dart';
import 'features/safety/cubit/safety_cubit.dart';
import 'features/trip/data/repos/maps_repo.dart';
import 'features/trip/data/repos/trip_repo.dart';
import 'features/trips/data/repos/trips_repo.dart';

final sl = GetIt.instance;

Future<void> init() async {
  if (sl.isRegistered<DioClient>()) return;

  // ── Core: session + single configured backend dio ─────────────────────────
  sl.registerLazySingleton<SessionManager>(() => SessionManager());
  sl.registerLazySingleton<DioClient>(() => DioClient(sl<SessionManager>()));
  // External datasource (Nominatim place search) shares the same dio; the auth
  // interceptor only attaches the token to our backend host.
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);

  // ── Auth ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepo>(
    () => AuthRepo(sl<DioClient>(), sl<SessionManager>()),
  );

  // ── Backend trip / map / driver repos (real HTTP) ─────────────────────────
  sl.registerLazySingleton<MapsRepo>(() => MapsRepo(sl<DioClient>()));
  sl.registerLazySingleton<PlacesRepo>(() => PlacesRepo(sl<DioClient>()));
  sl.registerLazySingleton<ProfileRepo>(() => ProfileRepo(sl<DioClient>()));
  sl.registerLazySingleton<WalletRepo>(() => WalletRepo(sl<DioClient>()));
  sl.registerLazySingleton<NotificationsRepo>(
    () => NotificationsRepo(sl<DioClient>()),
  );
  sl.registerLazySingleton<TripRepo>(() => TripRepo(sl<DioClient>()));
  sl.registerLazySingleton<DriverRepo>(() => DriverRepo(sl<DioClient>()));
  // In-trip chat: HTTP repo + the shared /ws real-time client (used by both
  // rider and driver roles — one app, one socket).
  sl.registerLazySingleton<ChatRepo>(() => ChatRepo(sl<DioClient>()));
  sl.registerLazySingleton<SafetyCheckRepo>(
    () => SafetyCheckRepo(sl<DioClient>()),
  );
  sl.registerLazySingleton<TripSocketService>(
    () => TripSocketService(sl<SessionManager>()),
  );
  sl.registerLazySingleton<TripsRepo>(() => TripsRepo(sl<DioClient>()));
  sl.registerLazySingleton<DriverEarningsRepo>(
    () => DriverEarningsRepo(sl<DioClient>()),
  );
  sl.registerLazySingleton<ProfileApiService>(
    () => ProfileApiService(sl<DioClient>()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepository(sl<ProfileApiService>()),
  );

  // ── Place search (Nominatim) for the rider "where to?" autocomplete ───────
  sl.registerLazySingleton<NominatimRemoteDatasource>(
    () => NominatimRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<PlacesRepository>(
    () => NominatimRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => SearchPlacesUsecase(sl()));
  sl.registerLazySingleton(() => const GetUserLocationUsecase());

  // ── Safety: trusted contacts persisted locally on-device only ─────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  // Stale-while-revalidate cache (profile, saved locations, trip history).
  sl.registerLazySingleton<LocalCache>(
    () => LocalCache(sl<SharedPreferences>(), sl<SessionManager>()),
  );
  sl.registerLazySingleton<EmergencyContactsRepo>(
    () => EmergencyContactsRepo(sl<SharedPreferences>(), sl<SessionManager>()),
  );
  sl.registerLazySingleton<LiveShareRepo>(
    () => LiveShareRepo(sl<DioClient>()),
  );

  // ── Cubits ────────────────────────────────────────────────────────────────
  sl.registerFactory(() => HomeCubit(sl<MapsRepo>(), sl<LocalCache>()));
  sl.registerFactory(
    () => SafetyCubit(sl<EmergencyContactsRepo>(), sl<LiveShareRepo>()),
  );

  // Warm the in-memory token cache so the interceptor can attach it.
  await sl<SessionManager>().bootstrap();
}
