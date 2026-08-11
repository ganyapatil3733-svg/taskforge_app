import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/splash_screen.dart';
import 'screens/notification_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ================= NOTIFICATION =================

  await NotificationService.init();

  // ================= RUN APP =================

  runApp(const TaskManagementApp());
}

// =====================================================
// TASK MANAGEMENT APP
// =====================================================

class TaskManagementApp extends StatefulWidget {
  const TaskManagementApp({super.key});

  @override
  State<TaskManagementApp> createState() =>
      _TaskManagementAppState();
}

// =====================================================
// APP STATE
// =====================================================

class _TaskManagementAppState
    extends State<TaskManagementApp> {
  // ===================================================
  // DEFAULT THEME
  // ===================================================

  ThemeMode themeMode = ThemeMode.light;

  // ===================================================
  // INIT
  // ===================================================

  @override
  void initState() {
    super.initState();

    loadTheme();
  }

  // ===================================================
  // LOAD SAVED THEME
  // ===================================================

  Future<void> loadTheme() async {
    final prefs =
    await SharedPreferences.getInstance();

    final savedTheme =
    prefs.getString("themeMode");

    if (!mounted) return;

    setState(() {
      if (savedTheme == "dark") {
        themeMode = ThemeMode.dark;
      } else {
        themeMode = ThemeMode.light;
      }
    });
  }

  // ===================================================
  // CHANGE THEME
  // ===================================================

  Future<void> changeTheme(ThemeMode mode) async {
    // -------------------------------------------------
    // 1. Change theme immediately
    // -------------------------------------------------

    if (mounted) {
      setState(() {
        themeMode = mode;
      });
    }

    // -------------------------------------------------
    // 2. Save selected theme
    // -------------------------------------------------

    final prefs =
    await SharedPreferences.getInstance();

    if (mode == ThemeMode.dark) {
      await prefs.setString(
        "themeMode",
        "dark",
      );
    } else {
      await prefs.setString(
        "themeMode",
        "light",
      );
    }
  }

  // ===================================================
  // BUILD
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Task Management',

      // =================================================
      // LIGHT THEME
      // =================================================

      theme: AppTheme.lightTheme,

      // =================================================
      // DARK THEME
      // =================================================

      darkTheme: AppTheme.darkTheme,

      // =================================================
      // CURRENT THEME
      // =================================================

      themeMode: themeMode,

      // =================================================
      // SPLASH SCREEN
      // =================================================

      home: SplashScreen(
        onThemeChanged: changeTheme,
      ),
    );
  }
}