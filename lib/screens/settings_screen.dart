import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'edit_profile_screen.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  final void Function(ThemeMode) onThemeChanged;

  const SettingsScreen({super.key, required this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String name = "User";
  String email = "No Email";

  String? profileImage;

  ThemeMode selectedTheme = ThemeMode.light;

  // =====================================================
  // INIT
  // =====================================================

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // =====================================================
  // LOAD SETTINGS
  // =====================================================

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // ===================================================
    // CURRENT USER EMAIL
    // ===================================================

    final currentEmail = prefs.getString("currentUserEmail");

    if (currentEmail == null || currentEmail.isEmpty) {
      if (!mounted) return;

      setState(() {
        name = "User";
        email = "No Email";
      });

      return;
    }

    // ===================================================
    // USER-SPECIFIC KEY
    // ===================================================

    final userKey = "user_$currentEmail";

    final userDataString = prefs.getString(userKey);

    // ===================================================
    // USER DATA LOAD
    // ===================================================

    if (userDataString != null) {
      try {
        final userData = jsonDecode(userDataString);

        if (!mounted) return;

        setState(() {
          name = userData["name"]?.toString() ?? "User";

          email = userData["email"]?.toString() ?? currentEmail;
        });
      } catch (e) {
        debugPrint("USER DATA LOAD ERROR: $e");

        if (!mounted) return;

        setState(() {
          name = "User";
          email = currentEmail;
        });
      }
    } else {
      if (!mounted) return;

      setState(() {
        name = "User";
        email = currentEmail;
      });
    }

    // ===================================================
    // PROFILE IMAGE
    // ===================================================

    final savedImage = prefs.getString("profileImage_$currentEmail");

    if (!mounted) return;

    setState(() {
      profileImage = savedImage;
    });

    // ===================================================
    // THEME
    // ===================================================

    final savedTheme = prefs.getString("themeMode");

    final loadedTheme = savedTheme == "dark" ? ThemeMode.dark : ThemeMode.light;

    if (!mounted) return;

    setState(() {
      selectedTheme = loadedTheme;
    });

    widget.onThemeChanged(loadedTheme);
  }

  // =====================================================
  // CHANGE THEME
  // =====================================================

  Future<void> changeTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      "themeMode",
      mode == ThemeMode.dark ? "dark" : "light",
    );

    if (!mounted) return;

    setState(() {
      selectedTheme = mode;
    });

    widget.onThemeChanged(mode);
  }

  // =====================================================
  // THEME POPUP
  // =====================================================

  Future<void> showThemePopup() async {
    await showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Theme Mode",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // =================================================
              // LIGHT
              // =================================================
              RadioListTile<ThemeMode>(
                value: ThemeMode.light,

                groupValue: selectedTheme,

                onChanged: (value) async {
                  if (value != null) {
                    await changeTheme(value);

                    if (mounted) {
                      Navigator.pop(dialogContext);
                    }
                  }
                },

                title: const Text(
                  "Light",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                subtitle: const Text("Use light theme"),

                secondary: const Icon(Icons.light_mode, color: Colors.orange),
              ),

              const Divider(),

              // =================================================
              // DARK
              // =================================================
              RadioListTile<ThemeMode>(
                value: ThemeMode.dark,

                groupValue: selectedTheme,

                onChanged: (value) async {
                  if (value != null) {
                    await changeTheme(value);

                    if (mounted) {
                      Navigator.pop(dialogContext);
                    }
                  }
                },

                title: const Text(
                  "Dark",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                subtitle: const Text("Use dark theme"),

                secondary: const Icon(Icons.dark_mode, color: Colors.indigo),
              ),
            ],
          ),

          // =================================================
          // CANCEL
          // =================================================
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  Future<void> logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Logout",
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),

          content: const Text("Are you sure you want to logout?"),

          actions: [
            // ================= NO =================
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text(
                "No",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            // ================= YES =================
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text("Yes"),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // ===================================================
    // IMPORTANT
    // ===================================================
    //
    // User data DELETE करू नका.
    //
    // फक्त currentUserEmail remove करायचा.
    //
    // त्यामुळे पुन्हा त्याच email/password ने
    // login करता येईल.
    //
    // ===================================================

    await prefs.remove("currentUserEmail");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(
        builder: (context) =>
            LoginScreen(onThemeChanged: widget.onThemeChanged),
      ),

      (route) => false,
    );
  }

  // =====================================================
  // PROFILE AVATAR
  // =====================================================

  Widget profileAvatar() {
    if (profileImage != null && profileImage!.isNotEmpty) {
      final file = File(profileImage!);

      if (file.existsSync()) {
        return CircleAvatar(radius: 42, backgroundImage: FileImage(file));
      }
    }

    return const CircleAvatar(
      radius: 42,

      backgroundColor: Colors.blue,

      child: Icon(Icons.person, color: Colors.white, size: 45),
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // =================================================
      // APP BAR
      // =================================================
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        centerTitle: true,
      ),

      // =================================================
      // BODY
      // =================================================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // =================================================
            // PROFILE
            // =================================================
            const Text(
              "Profile",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Card(
              elevation: 4,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Row(
                  children: [
                    // PROFILE IMAGE
                    profileAvatar(),

                    const SizedBox(width: 18),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // NAME
                          Text(
                            name,

                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // EMAIL
                          Text(
                            email,

                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // EDIT PROFILE
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (context) => EditProfileScreen(
                                    name: name,
                                    email: email,
                                  ),
                                ),
                              );

                              await loadSettings();
                            },

                            icon: const Icon(Icons.edit, size: 18),

                            label: const Text("Edit Profile"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // =================================================
            // APPEARANCE
            // =================================================
            const Text(
              "Appearance",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // =================================================
            // THEME MODE
            // =================================================
            Card(
              elevation: 4,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              child: ListTile(
                onTap: showThemePopup,

                leading: Icon(
                  selectedTheme == ThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.light_mode,

                  color: selectedTheme == ThemeMode.dark
                      ? Colors.indigo
                      : Colors.orange,
                ),

                title: const Text(
                  "Theme Mode",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                subtitle: Text(
                  selectedTheme == ThemeMode.dark ? "Dark" : "Light",
                ),

                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              ),
            ),

            const SizedBox(height: 30),

            // =================================================
            // ACCOUNT
            // =================================================
            const Text(
              "Account",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // =================================================
            // LOGOUT
            // =================================================
            SizedBox(
              width: double.infinity,

              height: 55,

              child: ElevatedButton.icon(
                onPressed: logout,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,

                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                icon: const Icon(Icons.logout),

                label: const Text(
                  "Logout",

                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
