import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/app_colors.dart';

class AppTheme {
  // =====================================================
  // LIGHT THEME
  // =====================================================

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    brightness: Brightness.light,

    scaffoldBackgroundColor:
    AppColors.background,

    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),

    textTheme:
    GoogleFonts.poppinsTextTheme(),

    // ================= APP BAR =================

    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.black,
    ),

    // ================= CARD =================

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(15),
      ),
    ),

    // ================= BUTTON =================

    elevatedButtonTheme:
    ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor:
        AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize:
        const Size(double.infinity, 55),
        shape:
        RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
      ),
    ),

    // ================= INPUT =================

    inputDecorationTheme:
    InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,

      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),

      border:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),

      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),

      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(16),
        borderSide:
        const BorderSide(
          color: AppColors.primary,
          width: 2,
        ),
      ),
    ),

    // ================= BOTTOM NAV =================

    bottomNavigationBarTheme:
    const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      type:
      BottomNavigationBarType.fixed,
    ),
  );

  // =====================================================
  // DARK THEME
  // =====================================================

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,

    brightness: Brightness.dark,

    // ================= BACKGROUND =================

    scaffoldBackgroundColor:
    Colors.black,

    colorScheme:
    ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ),

    textTheme:
    GoogleFonts.poppinsTextTheme(
      ThemeData.dark().textTheme,
    ),

    // ================= APP BAR =================

    appBarTheme:
    const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
    ),

    // ================= CARD =================

    cardTheme: CardThemeData(
      color:
      const Color(0xFF1E1E1E),

      elevation: 4,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(15),
      ),
    ),

    // ================= BUTTON =================

    elevatedButtonTheme:
    ElevatedButtonThemeData(
      style:
      ElevatedButton.styleFrom(
        backgroundColor:
        AppColors.primary,

        foregroundColor:
        Colors.white,

        minimumSize:
        const Size(
          double.infinity,
          55,
        ),

        shape:
        RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
      ),
    ),

    // ================= INPUT =================

    inputDecorationTheme:
    InputDecorationTheme(
      filled: true,

      fillColor:
      const Color(0xFF1E1E1E),

      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),

      border:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(16),
        borderSide:
        BorderSide.none,
      ),

      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(16),
        borderSide:
        BorderSide.none,
      ),

      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(16),
        borderSide:
        const BorderSide(
          color: AppColors.primary,
          width: 2,
        ),
      ),

      hintStyle:
      const TextStyle(
        color: Colors.grey,
      ),
    ),

    // ================= BOTTOM NAV =================

    bottomNavigationBarTheme:
    const BottomNavigationBarThemeData(
      backgroundColor:
      Color(0xFF1E1E1E),

      selectedItemColor:
      Colors.blue,

      unselectedItemColor:
      Colors.grey,

      type:
      BottomNavigationBarType.fixed,
    ),

    // ================= DIVIDER =================

    dividerTheme:
    const DividerThemeData(
      color:
      Color(0xFF333333),
    ),
  );
}