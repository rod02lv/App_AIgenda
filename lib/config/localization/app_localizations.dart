// lib/config/localization/app_localizations.dart
//
// Lightweight localization engine — plain JSON, NO code generation
// (no .arb files, no `flutter gen-l10n`, no build_runner).
//
// How it works:
// 1. On startup (and every time the language changes), LocaleCubit calls
//    AppLocalizations.instance.load('en' | 'ar').
// 2. That reads lib/config/localization/<code>.json into memory.
// 3. Anywhere in the app, AppLocalizations.instance.tr('key') returns the
//    string for the currently loaded language.
//
// AppStrings (core/constants/app_strings.dart) wraps this so existing
// call sites like `AppStrings.loginTitle` keep working unchanged and
// automatically return the translated text.

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class AppLocalizations {
  AppLocalizations._();
  static final AppLocalizations instance = AppLocalizations._();

  Map<String, String> _strings = {};
  String _languageCode = 'en';

  String get languageCode => _languageCode;

  /// Loads the JSON file for [languageCode] ('en' or 'ar').
  /// Must be declared under `flutter: assets:` in pubspec.yaml — see
  /// README_localization.md for the exact lines to add.
  Future<void> load(String languageCode) async {
    final path = 'lib/config/localization/$languageCode.json';
    try {
      final jsonStr = await rootBundle.loadString(path);
      final Map<String, dynamic> data =
          jsonStr.trim().isEmpty ? {} : json.decode(jsonStr) as Map<String, dynamic>;
      _strings = data.map((key, value) => MapEntry(key, value.toString()));
      _languageCode = languageCode;
    } catch (e) {
      // If the asset is missing/misconfigured, fail safe instead of
      // crashing the whole app — every AppStrings.xxx will just show
      // its raw key, which is an obvious (and debuggable) fallback.
      _strings = {};
      _languageCode = languageCode;
    }
  }

  /// Returns the translated string for [key], or the key itself if no
  /// translation is found (so a missing entry is visible, not a crash).
  String tr(String key) => _strings[key] ?? key;
}
