import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/session_manager.dart';
import '../../core/widgets/main_shell.dart';
import '../../features/auth/views/driver_signup_view.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/signup_view.dart';
import '../../features/auth/views/verify_otp_view.dart';
import '../../features/driver/active_trip/driver_trip_cubit.dart'
    as driver_active;
import '../../features/driver/active_trip/driver_trip_screen.dart'
    as driver_active_view;
import '../../features/driver/data/driver_repo.dart';
import '../../features/driver/dispatch/driver_dispatch_cubit.dart';
import '../../features/driver/driver_earnings/views/driver_earnings_view.dart';
import '../../features/driver/driver_home/views/driver_home_view.dart';
import '../../features/driver/driver_payment/views/driver_payment_view.dart';
import '../../features/driver/driver_profile/views/driver_profile_view.dart';
import '../../features/driver/driver_trips/views/driver_trip_history_view.dart';
import '../../features/help/views/help_support_view.dart';
import '../../features/home/views/home_view.dart';
import '../../features/home/views/manage_saved_locations_view.dart';
import '../../features/home/views/pick_on_map_view.dart';
import '../../features/home/views/search_location_view.dart';
import '../../features/notifications/views/notifications_view.dart';
import '../../features/payment/views/payment_view.dart';
import '../../features/profile/views/edit_profile_view.dart';
import '../../features/profile/views/profile_view.dart';
import '../../features/profile/views/settings_view.dart';
import '../../features/role_selection/views/role_selection_view.dart';
import '../../features/safety/cubit/safety_cubit.dart';
import '../../features/safety/views/safety_view.dart';
import '../../features/splash/views/splash_view.dart';
import '../../features/trip/data/repos/maps_repo.dart';
import '../../features/trip/data/repos/trip_repo.dart';
import '../../features/trip/presentation/tracking/trip_tracking_cubit.dart';
import '../../features/trip/presentation/tracking/trip_tracking_screen.dart';
import '../../features/trips/data/models/trip_model.dart';
import '../../features/trips/views/trip_details_view.dart';
import '../../features/trips/views/trip_history_view.dart';
import '../../injection_container.dart';


part 'app_routes_rider.dart';
part 'app_routes_driver.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      ..._riderRoutes,
      ..._driverRoutes,
    ],
  );
}
