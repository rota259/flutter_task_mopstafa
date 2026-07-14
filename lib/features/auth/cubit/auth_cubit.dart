import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../core/services/session_manager.dart';
import '../data/models/auth_model.dart';
import '../data/repos/auth_repo.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo;
  final SessionManager _session;

  AuthCubit(this._repo, this._session) : super(const AuthInitial());

  bool get isBusy => state is AuthLoading;

  /// Boot-time session restore with stale-while-revalidate: show the cached
  /// user instantly (no boot spinner), then verify the token + refresh the
  /// profile via GET /me in the background.
  Future<void> tryRestoreSession() async {
    if (!_session.isLoggedIn) {
      emit(const Unauthenticated());
      return;
    }
    // 1) Instant: last-known user from secure storage, if any.
    final cachedJson = await _session.readUser();
    if (cachedJson != null) {
      emit(Authenticated(UserModel.fromJson(cachedJson)));
    } else {
      emit(const AuthLoading());
    }
    // 2) Revalidate: refresh from the backend (me() re-persists the user).
    try {
      final user = await _repo.me();
      emit(Authenticated(user));
    } catch (_) {
      // A genuine 401 is handled globally by the dio interceptor (session
      // cleared → bounce to login). Here we only decide the boot state: keep a
      // cached user signed in (offline-friendly); with nothing cached, we can't
      // prove a valid session, so fall back to logged-out.
      if (cachedJson == null) {
        await _session.clear();
        emit(const Unauthenticated());
      }
    }
  }

  Future<void> login({required String email, required String password}) async {
    if (isBusy) return; // guard against double-submit
    emit(const AuthLoading());
    try {
      final session = await _repo.login(email: email, password: password);
      emit(Authenticated(session.user));
    } on ApiError catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      // Safety net: any unexpected error must still clear the loading state.
      emit(AuthFailure('Something went wrong. Please try again. ($e)'));
    }
  }

  /// Registers a rider. On success the backend has emailed an OTP but NOT
  /// logged the user in — we emit [OtpRequired] so the UI routes to the
  /// verify-otp screen. Authentication happens later in [verifyOtp].
  Future<void> registerRider({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    if (isBusy) return;
    emit(const AuthLoading());
    try {
      final userId = await _repo.registerRider(
        name: name,
        phone: phone,
        email: email,
        password: password,
      );
      emit(OtpRequired(userId: userId, email: email, isDriver: false));
    } on ApiError catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('Something went wrong. Please try again. ($e)'));
    }
  }

  Future<void> registerDriver({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String licenseNumber,
    required VehicleInfo vehicleInfo,
  }) async {
    if (isBusy) return;
    emit(const AuthLoading());
    try {
      final userId = await _repo.registerDriver(
        name: name,
        phone: phone,
        email: email,
        password: password,
        licenseNumber: licenseNumber,
        vehicleInfo: vehicleInfo,
      );
      emit(OtpRequired(userId: userId, email: email, isDriver: true));
    } on ApiError catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('Something went wrong. Please try again. ($e)'));
    }
  }

  /// Confirms the emailed OTP. On success the account is verified and tokens
  /// are persisted → emits [Authenticated] so the whole app transitions to the
  /// signed-in state (drawer, profile, etc. all react).
  Future<void> verifyOtp({
    required String userId,
    required String otp,
  }) async {
    if (isBusy) return;
    emit(const AuthLoading());
    try {
      final session = await _repo.verifyOtp(userId: userId, otp: otp);
      emit(Authenticated(session.user));
    } on ApiError catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('Something went wrong. Please try again. ($e)'));
    }
  }

  /// Requests a fresh OTP. Deliberately does NOT touch cubit state (so it can't
  /// disable the whole screen or trip the shared listeners) — the caller awaits
  /// the result and shows its own inline feedback. Rethrows [ApiError].
  Future<void> resendOtp({required String userId}) {
    return _repo.resendOtp(userId: userId);
  }

  Future<void> deleteAccount({required String password}) async {
    if (isBusy) return;
    emit(const AuthLoading());
    try {
      await _repo.deleteAccount(password: password);
      emit(const Unauthenticated());
    } on ApiError catch (e) {
      emit(AuthFailure(e.message));
    } catch (e) {
      emit(AuthFailure('Something went wrong. Please try again. ($e)'));
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(const Unauthenticated());
  }

  /// Refreshes the cached user after a profile edit or photo upload — every
  /// screen watching [AuthCubit] (profile, settings, drawer) picks up the
  /// change immediately, without a full re-login.
  Future<void> setUser(UserModel user) async {
    await _session.saveUser(user.toJson());
    emit(Authenticated(user));
  }
}
