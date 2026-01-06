import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hall.dart';
import '../screens/logindetail_page.dart';
import '../screens/signup_page.dart';
import '../screens/hall_preview_page.dart';
import '../screens/admin_login_page.dart';
import '../theme/app_colors.dart';
import '../main.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatelessWidget {
  final Hall? hall;
  const LoginPage({super.key, this.hall});

  void _handleSocialLogin(BuildContext context, String platform) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.black),
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pop(context);

      // ✅ Set login state via AuthProvider
      Provider.of<AuthProvider>(context, listen: false).login('user', 'password');

      if (hall != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HallPreviewPage(hall: hall!)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Logged in successfully via $platform"),
          backgroundColor: Colors.green,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/logo.jpg', height: 100),
                const SizedBox(height: 20),
                Text(
                  "EliteSpace",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 60),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LoginDetailPage(hall: hall),
                            ),
                          );
                        },
                        child: const Text(
                          "LOGIN",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SignupPage(hall: hall),
                            ),
                          );
                        },
                        child: const Text("SIGN UP"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminLoginPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Admin Login",
                      style:
                      TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                socialButton(context, "Continue with Google"),
                socialButton(context, "Continue with Apple ID"),
                socialButton(context, "Continue with Facebook"),
              ],
            ),
          ),
          Positioned(
            top: 40,
            left: 0,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 28, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget socialButton(BuildContext context, String text) {
    return InkWell(
      onTap: () => _handleSocialLogin(
          context, text.replaceFirst("Continue with ", "")),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
            ),
          ],
        ),
        child: Text(text, style: const TextStyle(letterSpacing: 0.3)),
      ),
    );
  }
}
