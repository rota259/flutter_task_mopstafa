import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../constants/app_colors.dart';
import '../services/session_manager.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final SessionManager _session;

  ThemeCubit(this._session) : super(ThemeMode.light) {
    AppColors.setLight();
  }

  /// Restores the persisted preference — call once at boot, before the first
  /// frame if possible, so the app doesn't flash light then switch to dark.
  Future<void> hydrate() async {
    final isDark = await _session.readDarkMode();
    if (isDark) {
      AppColors.setDark();
      emit(ThemeMode.dark);
    }
  }

  Future<void> toggleTheme() async {
    final goingDark = state == ThemeMode.light;
    if (goingDark) {
      AppColors.setDark();
      emit(ThemeMode.dark);
    } else {
      AppColors.setLight();
      emit(ThemeMode.light);
    }
    await _session.saveDarkMode(goingDark);
  }
}
