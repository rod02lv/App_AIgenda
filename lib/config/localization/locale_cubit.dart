// lib/config/localization/locale_cubit.dart
//
// Owns the app's current language. Fits the existing Bloc/Cubit
// architecture used everywhere else in the app.
//
// - init() is called once in main(), BEFORE runApp(), so the very first
//   frame already shows the correct language (no flash of the wrong
//   language or raw keys).
// - changeLocale() is called from the Language bottom sheet in Settings.
//   It persists the choice and reloads AppLocalizations, then emits a
//   new state so MaterialApp.router rebuilds with the new locale.

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';
import 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState(AppLanguage.english));

  static const _kLanguageKey = 'app_language';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_kLanguageKey) ?? 'english';
    final language = AppLanguageX.fromStorageKey(stored);
    await AppLocalizations.instance.load(language.locale.languageCode);
    emit(LocaleState(language));
  }

  Future<void> changeLocale(AppLanguage language) async {
    if (language == state.language) return;
    await AppLocalizations.instance.load(language.locale.languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguageKey, language.storageKey);
    emit(LocaleState(language));
  }
}
