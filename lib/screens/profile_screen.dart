import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'edit_profile_screen.dart';
import 'forgot_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const ProfileScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = "User";
  String email = "No Email";

  File? profileImage;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // =====================================================
  // LOAD CURRENT LOGGED-IN USER
  // =====================================================

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    final currentEmail = prefs
        .getString("currentUserEmail")
        ?.trim()
        .toLowerCase();

    if (currentEmail == null || currentEmail.isEmpty) {
      if (!mounted) return;

      setState(() {
        name = "User";
        email = "No Email";
        profileImage = null;
      });

      return;
    }

    // Same key used during Signup
    final userKey = "user_$currentEmail";

    final userDataString = prefs.getString(userKey);

    if (userDataString == null) {
      if (!mounted) return;

      setState(() {
        name = "User";
        email = currentEmail;
        profileImage = null;
      });

      return;
    }

    try {
      final userData = jsonDecode(userDataString);

      final savedName = userData["name"]?.toString() ?? "User";

      final savedEmail =
          userData["email"]?.toString() ?? currentEmail;

      // Separate profile image for every user
      final imageKey = "profileImage_$currentEmail";

      final imagePath = prefs.getString(imageKey);

      File? loadedImage;

      if (imagePath != null && imagePath.isNotEmpty) {
        final file = File(imagePath);

        if (file.existsSync()) {
          loadedImage = file;
        }
      }

      if (!mounted) return;

      setState(() {
        name = savedName;
        email = savedEmail;
        profileImage = loadedImage;
      });
    } catch (e) {
      debugPrint("PROFILE LOAD ERROR: $e");

      if (!mounted) return;

      setState(() {
        name = "User";
        email = currentEmail;
        profileImage = null;
      });
    }
  }

  // =====================================================
  // PICK PROFILE IMAGE
  // =====================================================

  Future<void> pickImage() async {
    final currentEmail = email.trim().toLowerCase();

    if (currentEmail.isEmpty || currentEmail == "no email") {
      return;
    }

    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // Separate image for every user
    final imageKey = "profileImage_$currentEmail";

    await prefs.setString(imageKey, image.path);

    if (!mounted) return;

    setState(() {
      profileImage = File(image.path);
    });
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
        title: const Text("Profile"),
        centerTitle: true,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),

          onPressed: () {
            // =================================================
            // GO BACK TO HOME TAB
            // =================================================

            if (widget.onBackToHome != null) {
              widget.onBackToHome!();
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),

      // =================================================
      // BODY
      // =================================================

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const SizedBox(height: 20),

            // =================================================
            // PROFILE IMAGE
            // =================================================

            GestureDetector(
              onTap: pickImage,

              child: CircleAvatar(
                radius: 55,

                backgroundColor: Colors.blue,

                backgroundImage: profileImage != null
                    ? FileImage(profileImage!)
                    : null,

                child: profileImage == null
                    ? const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 60,
                )
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            // =================================================
            // NAME
            // =================================================

            Text(
              name,

              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // =================================================
            // EMAIL
            // =================================================

            Text(
              email,

              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            // =================================================
            // NAME CARD
            // =================================================

            Card(
              elevation: 5,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: ListTile(
                leading: const Icon(
                  Icons.person,
                  color: Colors.blue,
                ),

                title: const Text("Name"),

                subtitle: Text(name),
              ),
            ),

            const SizedBox(height: 15),

            // =================================================
            // EMAIL CARD
            // =================================================

            Card(
              elevation: 5,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: ListTile(
                leading: const Icon(
                  Icons.email,
                  color: Colors.green,
                ),

                title: const Text("Email"),

                subtitle: Text(email),
              ),
            ),

            const SizedBox(height: 30),

            // =================================================
            // EDIT PROFILE
            // =================================================

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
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

                  // Updated name/email reload
                  await loadUser();
                },

                icon: const Icon(Icons.edit),

                label: const Text(
                  "Edit Profile",

                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // =================================================
            // FORGOT PASSWORD
            // =================================================

            SizedBox(
              width: double.infinity,
              height: 50,

              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (context) =>
                      const ForgotPasswordScreen(),
                    ),
                  );
                },

                icon: const Icon(Icons.lock_reset),

                label: const Text(
                  "Forgot Password",

                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}