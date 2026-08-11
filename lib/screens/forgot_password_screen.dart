import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  // =====================================================
  // RESET PASSWORD
  // =====================================================

  Future<void> resetPassword() async {
    final email = emailController.text.trim().toLowerCase();

    final newPassword = passwordController.text.trim();

    final confirmPassword = confirmPasswordController.text.trim();

    // =====================================================
    // EMPTY CHECK
    // =====================================================

    if (email.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));

      return;
    }

    // =====================================================
    // PASSWORD MATCH
    // =====================================================

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match!")));

      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // =====================================================
    // SAME USER KEY USED IN SIGNUP + LOGIN
    // =====================================================

    final userKey = "user_$email";

    debugPrint("FORGOT PASSWORD USER KEY: $userKey");

    // =====================================================
    // GET USER DATA
    // =====================================================

    final userDataString = prefs.getString(userKey);

    debugPrint("FORGOT PASSWORD USER DATA: $userDataString");

    // =====================================================
    // USER NOT FOUND
    // =====================================================

    if (userDataString == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Email does not match!")));

      return;
    }

    try {
      // ===================================================
      // DECODE USER DATA
      // ===================================================

      final Map<String, dynamic> userData = Map<String, dynamic>.from(
        jsonDecode(userDataString),
      );

      final savedEmail =
          userData["email"]?.toString().trim().toLowerCase() ?? "";

      // ===================================================
      // EMAIL CHECK
      // ===================================================

      if (email != savedEmail) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Email does not match!")));

        return;
      }

      // ===================================================
      // UPDATE PASSWORD
      // ===================================================

      userData["password"] = newPassword;

      await prefs.setString(userKey, jsonEncode(userData));

      // ===================================================
      // SUCCESS
      // ===================================================

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password changed successfully!")),
      );

      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      debugPrint("PASSWORD RESET ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong. Please try again."),
        ),
      );
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password"), centerTitle: true),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              const SizedBox(height: 30),

              // =================================================
              // ICON
              // =================================================
              const Icon(Icons.lock_reset, size: 80, color: Colors.blue),

              const SizedBox(height: 20),

              // =================================================
              // TITLE
              // =================================================
              const Text(
                "Reset Your Password",

                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 30),

              // =================================================
              // EMAIL
              // =================================================
              TextField(
                controller: emailController,

                keyboardType: TextInputType.emailAddress,

                decoration: const InputDecoration(
                  labelText: "Email",

                  prefixIcon: Icon(Icons.email),

                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // =================================================
              // NEW PASSWORD
              // =================================================
              TextField(
                controller: passwordController,

                obscureText: obscurePassword,

                decoration: InputDecoration(
                  labelText: "New Password",

                  prefixIcon: const Icon(Icons.lock),

                  border: const OutlineInputBorder(),

                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),

                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // =================================================
              // CONFIRM PASSWORD
              // =================================================
              TextField(
                controller: confirmPasswordController,

                obscureText: obscureConfirmPassword,

                decoration: InputDecoration(
                  labelText: "Confirm Password",

                  prefixIcon: const Icon(Icons.lock),

                  border: const OutlineInputBorder(),

                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),

                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // =================================================
              // RESET BUTTON
              // =================================================
              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton(
                  onPressed: resetPassword,

                  child: const Text(
                    "Reset Password",

                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }
}
