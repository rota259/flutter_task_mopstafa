import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/session_manager.dart';

/// App language preference (Arabic default, English optional). Mirrors
/// [ThemeCubit]: hydrate at boot, persist on change via [SessionManager].
class LocaleCubit extends Cubit<Locale> {
  final SessionManager _session;

  static const supported = [Locale('ar'), Locale('en')];

  LocaleCubit(this._session) : super(const Locale('ar'));

  Future<void> hydrate() async {
    final code = await _session.readLocale();
    if (code != null && code.isNotEmpty) emit(Locale(code));
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode == state.languageCode) return;
    emit(locale);
    await _session.saveLocale(locale.languageCode);
  }
}
