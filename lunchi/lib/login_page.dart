import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';

import 'admin_page.dart';
import 'home_page.dart';
import 'signup_page.dart';
import 'forgot_password_page.dart';
import 'auth_service.dart'; // Store token and user info
import 'config.dart'; // Global API URL

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController employeeIdController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _loginWithEmployeeId() async {
    final employeeId = employeeIdController.text.trim().toUpperCase();
    final password = passwordController.text.trim();

    if (employeeId.isEmpty || password.isEmpty) {
      _showError("Please fill in all fields");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'employeeId': employeeId,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        AuthService.token = json['token'];
        AuthService.user = json['user'];

        final bool isAdmin = AuthService.user?['is_admin'] == 1;
        final name = AuthService.user?['name'] ?? '';
        final empId = AuthService.user?['employeeId'] ?? '';
        final token = AuthService.token ?? '';

        if (isAdmin) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminPage(adminName: name, jwtToken: token),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => LunchifyHomePage(employeeName: name, employeeId: empId),
            ),
          );
        }
      } else {
        final error = jsonDecode(response.body)['message'] ?? 'Login failed';
        _showError(error);
      }
    } catch (e) {
      _showError("Server error: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  Future<void> _loginWithGoogle() async {
    setState(() => isLoading = true);
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => isLoading = false);
        return;
      }

      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/api/login/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': googleUser.email}),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        AuthService.token = json['token'];
        AuthService.user = json['user'];

        final bool isAdmin = AuthService.user?['isAdmin'] == true;
        final name = AuthService.user?['name'] ?? '';
        final empId = AuthService.user?['employeeId'] ?? '';
        final token = AuthService.token ?? '';

        if (isAdmin) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminPage(adminName: name, jwtToken: token),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => LunchifyHomePage(employeeName: name, employeeId: empId),
            ),
          );
        }
      } else {
        final error = jsonDecode(response.body)['message'] ?? 'Google login failed';
        _showError(error);
      }
    } catch (e) {
      _showError("Google login error: ${e.toString()}");
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFFFF6F4E); // coral orange accent color matching AdminPage
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Soft warm gradient background similar to AdminPage
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFECE5), Color(0xFFFFD9C9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 28),
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.fastfood_rounded, size: 46, color: accentColor),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      "LUNCHIFY",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                        letterSpacing: 2,
                        fontFamily: 'PlayfairDisplay', // use same elegant font family
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Welcome back!",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF6D4C41), // muted brownish color for text
                        fontWeight: FontWeight.w500,
                        fontFamily: 'PlayfairDisplay',
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: employeeIdController,
                      decoration: InputDecoration(
                        labelText: 'Employee ID',
                        prefixIcon: const Icon(Icons.badge_outlined, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        labelStyle: const TextStyle(fontFamily: 'PlayfairDisplay'),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        labelStyle: const TextStyle(fontFamily: 'PlayfairDisplay'),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _loginWithEmployeeId,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 6,
                          shadowColor: Colors.black38,
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                          "Login",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'PlayfairDisplay',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: isLoading ? null : _loginWithGoogle,
                        icon: Icon(Icons.login, color: accentColor),
                        label: Text(
                          "Login with Google",
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'PlayfairDisplay',
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: accentColor, width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
                            );
                          },
                          child: Text(
                            "Forgot Password?",
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'PlayfairDisplay',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const SignUpPage()),
                            );
                          },
                          child: const Text(
                            "Sign up",
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'PlayfairDisplay',
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
