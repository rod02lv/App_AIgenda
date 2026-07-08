import 'package:flutter/material.dart';

class AppIcons {
  // Navigation
  static const IconData home = Icons.home_rounded;
  static const IconData back = Icons.arrow_back_ios_new_rounded;
  static const IconData forward = Icons.arrow_forward_ios_rounded;

  // Auth
  static const IconData person = Icons.person_outline_rounded;
  static const IconData email = Icons.email_outlined;
  static const IconData key = Icons.key_outlined;
  static const IconData lockFilled = Icons.lock_outline_rounded;
  static const IconData visibility = Icons.visibility_outlined;
  static const IconData visibilityOff = Icons.visibility_off_outlined;

  // Status
  static const IconData checkEmail = Icons.mark_email_unread_rounded;
  static const IconData resetLock = Icons.lock_reset_rounded;
  static const IconData verified = Icons.verified_rounded;
  static const IconData pinOutlined = Icons.pin_outlined;



  // Profile
  static const IconData settings = Icons.settings_rounded;
  static const IconData camera = Icons.camera_alt_rounded;
  static const IconData edit = Icons.edit_rounded;
  static const IconData logout = Icons.power_settings_new_rounded;
  static const IconData language = Icons.language_rounded;
  static const IconData brightness = Icons.brightness_medium_rounded;
  static const IconData star = Icons.star_outline_rounded;
  static const IconData powerSettings = Icons.power_settings_new_rounded;
  static const IconData error = Icons.error;
  static const IconData check = Icons.check;
  static const IconData calendar = Icons.calendar_today_outlined;
  static const IconData work =Icons.work_outline_rounded;
  static const IconData darkMode =Icons.dark_mode_outlined;
  static const IconData notifications =Icons.notifications_none_outlined;


  static const IconData checkCircle = Icons.check_circle_outline_rounded;

  // Menu
  static const IconData book = Icons.menu_book_rounded;
  static const IconData login = Icons.login_rounded;


  // أضيفي في آخر الـ class
  static String displayFromCode(String? code) {
    if (code == null || code.isEmpty) return '📁';
    try {
      final codePoint = int.parse(code, radix: 16);
      return String.fromCharCode(codePoint);
    } catch (_) {
      return code; // لو مش hex (زي emoji مباشر) ارجعيه كما هو
    }
  }
}

