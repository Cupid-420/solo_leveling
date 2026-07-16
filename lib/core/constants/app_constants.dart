import 'package:flutter/material.dart';

/// Brand color used to seed the Material 3 color scheme, plus the
/// per-priority colors used across task chips/badges/charts so they
/// stay consistent everywhere.
class AppColors {
  static const Color seed = Color(0xFF5B5FEF); // indigo-violet
  static const Color success = Color(0xFF2FB380);
  static const Color warning = Color(0xFFE0A62B);
  static const Color danger = Color(0xFFE05C5C);

  static const Color priorityLow = Color(0xFF2FB380);
  static const Color priorityMedium = Color(0xFFE0A62B);
  static const Color priorityHigh = Color(0xFFE05C5C);
}

/// Small consistent spacing scale instead of magic numbers scattered
/// across every screen.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppStrings {
  static const String appName = 'Daily Task & Goal Tracker';
}
