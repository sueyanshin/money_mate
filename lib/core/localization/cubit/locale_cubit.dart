import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  final SharedPreferences _prefs;
  static const String _localeKey = "app_locale_code";
  LocaleCubit(this._prefs) : super(_loadInitialLocale(_prefs));

  static Locale _loadInitialLocale(SharedPreferences _prefs) {
    final code = _prefs.getString(_localeKey);
    return code == 'my' ? const Locale('my') : const Locale('en');
  }

  bool get isMyanmar => state.languageCode == "my";

  Future<void> setLocale(Locale locale) async {
    if (state.languageCode == locale.languageCode) return;
    emit(locale);
    await _prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> toggleLanguage(bool isMyanmar) async {
    await setLocale(isMyanmar ? const Locale('my') : const Locale('en'));
  }
}
