// lib/main.dart
import 'package:flutter/material.dart';
// import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/auth_service.dart';
import 'home_page.dart';
// import 'profile_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Materialize App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1214),
        useMaterial3: false,
      ),
      home: const SplashScreen(),
    );
  }
}

/// Splash that checks if a user is already saved and routes accordingly
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Future<void> checkLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('user');

    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return; // <-- IMPORTANT FIX

    if (user != null && user.isNotEmpty) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  @override
  Widget build(BuildContext context) {
    // Simple splash UI
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

/// Login Page (stateful to handle controllers + HTTP call)
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool loading = false;

  Future<void> _doLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email/username and password'),
        ),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final response = await AuthService.login(email, password);
      if (response['status'] == 'success') {
        // Save user locally
        await AuthService.saveUser(response['user']);
        // Navigate to home
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Login failed')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Colors and styles chosen to match your reference
    return Scaffold(
      backgroundColor: const Color(0xFF0E1C1F),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              children: [
                const SizedBox(height: 120),

                // Icon container
                Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF152528),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      height: 45,
                      width: 45,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Title
                const Text(
                  'Materialize',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Design & Material Selection',
                  style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 16),
                ),

                const SizedBox(height: 35),

                // Email label
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Email / Username',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 8),

                // Email input
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF152528),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      hintText: 'Enter your email or username',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(height: 25),

                // Password label
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Password',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 8),

                // Password input
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF152528),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      hintText: 'Enter your password',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(height: 10),

                // Forgot Password (right aligned)
                // Align(
                //   alignment: Alignment.centerRight,
                //   child: TextButton(
                //     onPressed: () {
                //     debugPrint('Forgot Password tapped');
                //     },
                //     style: TextButton.styleFrom(padding: EdgeInsets.zero),
                //     child: const Text(
                //       'Forgot Password?',
                //       style: TextStyle(color: Color(0xFFCEB39B)),
                //     ),
                //   ),
                // ),
                // const SizedBox(height: 30),

                // Login button (shows loader while logging in)
                GestureDetector(
                  onTap: () {
                    debugPrint("Login tapped");
                    if (!loading) _doLogin();
                  },
                  child: Container(
                    width: double.infinity,
                    height: 55,
                    decoration: BoxDecoration(
                      color: const Color(0xFF26C6F9),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                strokeWidth: 2.2,
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Sign up
                // Text.rich(
                //   TextSpan(
                //     text: "Don't have an account? ",
                //     style: const TextStyle(color: Colors.white70),
                //     children: [
                //       TextSpan(
                //         text: 'Sign Up',
                //         style: const TextStyle(
                //           color: Color(0xFFCEB39B),
                //           fontWeight: FontWeight.bold,
                //         ),
                //         // Add recognizer later for navigation
                //       ),
                //     ],
                //   ),
                // ),

                // const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
