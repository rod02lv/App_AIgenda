// lib/config/localization/locale_state.dart
//
// SINGLE canonical definition of AppLanguage.
// Before this feature, `enum AppLanguage` was declared twice
// (once inline in settings_screen.dart, once in language_bottom_sheet.dart)
// with slightly different members. Both files should now import THIS
// file instead of declaring their own copy.

import 'package:flutter/material.dart';

/// Supported app languages. To add a new language later:
/// 1. Add a case here.
/// 2. Add its Locale + storageKey below.
/// 3. Add a <lang>.json file next to en.json / ar.json.
enum AppLanguage { english, arabic }

extension AppLanguageX on AppLanguage {
  Locale get locale => switch (this) {
        AppLanguage.english => const Locale('en'),
        AppLanguage.arabic => const Locale('ar'),
      };

  String get displayName => switch (this) {
        AppLanguage.english => 'English',
        AppLanguage.arabic => 'العربية',
      };

  String get subtitle => switch (this) {
        AppLanguage.english => 'Recommended',
        AppLanguage.arabic => 'واجهة عربية بالكامل',
      };

  bool get isRecommended => this == AppLanguage.english;

  /// Value persisted in SharedPreferences under key 'app_language'.
  /// Kept identical to the original settings_screen.dart values
  /// ('english' / 'arabic') so anyone who already ran the old build
  /// doesn't lose their saved preference.
  String get storageKey => switch (this) {
        AppLanguage.english => 'english',
        AppLanguage.arabic => 'arabic',
      };

  static AppLanguage fromStorageKey(String key) =>
      key == 'arabic' ? AppLanguage.arabic : AppLanguage.english;
}

class LocaleState {
  final AppLanguage language;
  const LocaleState(this.language);

  Locale get locale => language.locale;
}
