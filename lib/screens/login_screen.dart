import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final void Function(ThemeMode) onThemeChanged;

  const LoginScreen({super.key, required this.onThemeChanged});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordHidden = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login"), centerTitle: true),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              const SizedBox(height: 40),

              const Icon(Icons.task_alt, size: 90, color: Colors.blue),

              const SizedBox(height: 20),

              const Text(
                "Welcome Back",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "Login to continue",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),

              const SizedBox(height: 40),

              // ================= EMAIL =================
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,

                decoration: InputDecoration(
                  labelText: "Email",
                  prefixIcon: const Icon(Icons.email),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ================= PASSWORD =================
              TextField(
                controller: passwordController,
                obscureText: isPasswordHidden,

                decoration: InputDecoration(
                  labelText: "Password",
                  prefixIcon: const Icon(Icons.lock),

                  suffixIcon: IconButton(
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),

                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ================= LOGIN =================
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: () async {
                    final email = emailController.text.trim().toLowerCase();

                    final password = passwordController.text.trim();

                    // ================= EMPTY =================

                    if (email.isEmpty || password.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please fill all fields")),
                      );

                      return;
                    }

                    final prefs = await SharedPreferences.getInstance();

                    // =================================================
                    // SAME KEY USED IN SIGNUP
                    // =================================================

                    final userKey = "user_$email";

                    debugPrint("LOGIN USER KEY: $userKey");

                    // =================================================
                    // GET USER
                    // =================================================

                    final userDataString = prefs.getString(userKey);

                    debugPrint("USER DATA: $userDataString");

                    if (userDataString == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Account not found. Please Sign Up again.",
                          ),
                        ),
                      );

                      return;
                    }

                    try {
                      final userData = jsonDecode(userDataString);

                      final savedPassword = userData["password"].toString();

                      // =================================================
                      // PASSWORD CHECK
                      // =================================================

                      if (password != savedPassword) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Invalid Email or Password"),
                          ),
                        );

                        return;
                      }

                      // =================================================
                      // LOGIN SUCCESS
                      // =================================================

                      await prefs.setString("currentUserEmail", email);

                      if (!mounted) return;

                      Navigator.pushReplacement(
                        context,

                        MaterialPageRoute(
                          builder: (context) =>
                              HomeScreen(onThemeChanged: widget.onThemeChanged),
                        ),
                      );
                    } catch (e) {
                      debugPrint("LOGIN ERROR: $e");

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Login error. Please Sign Up again."),
                        ),
                      );
                    }
                  },

                  child: const Text("Login", style: TextStyle(fontSize: 18)),
                ),
              ),

              const SizedBox(height: 20),

              // ================= SIGN UP =================
              Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  const Text("Don't have an account? "),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute(
                          builder: (context) => SignupScreen(
                            onThemeChanged: widget.onThemeChanged,
                          ),
                        ),
                      );
                    },

                    child: const Text("Sign Up"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }
}
