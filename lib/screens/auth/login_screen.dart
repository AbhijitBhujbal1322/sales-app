import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_config.dart';
import '../../utils/app_colors.dart';
import '../dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscure = true;
  bool loading = false;
  Future<void> login() async {
    await apiLogin();
  }

  Future<void> apiLogin() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(AppConfig.login),
        headers: {
          "Accept": "application/json",
        },
        body: {
          "action": "login",
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        },
      );
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print("Decoded Login Data:");
        print(data);

        SharedPreferences prefs =
        await SharedPreferences.getInstance();

        await prefs.setInt(
          "user_id",
          data["data"]["user_id"] ?? 0,
        );

        await prefs.setString(
          "user_name",
          data["data"]["name"] ?? "",
        );

        await prefs.setString(
          "role_name",
          data["data"]["role_name"] ?? "",
        );

        await prefs.setInt(
          "role_id",
          data["data"]["role_id"] ?? 0,
        );
        await prefs.setString(
          "session_id",
          data["data"]["session_id"] ?? "",
        );
        print("Saved User ID: ${data["data"]["user_id"]}");
        print("Saved Session ID: ${data["data"]["session_id"]}");
        print("Saved User ID: ${data["data"]["user_id"]}");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DashboardScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              jsonDecode(response.body)["message"],
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      loading = false;
    });
  }
  Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', userId);

    print("User Id :${userId}");
  }

  @override
  Widget build(BuildContext context) {
    Color textColor = AppColors.text(context);
    Color subTextColor = AppColors.subText(context);
    Color glassColor = AppColors.glass(context);
    Color borderColor = AppColors.border(context);
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.isDark(context)
                ? [
              const Color(0xff111827),
              const Color(0xff1E293B),
            ]
                : [
              AppColors.primary(context),
              AppColors.secondary(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 430,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: glassColor,
                        border: Border.all(
                          color: borderColor,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary(context),
                                  AppColors.secondary(context),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.4),
                                  blurRadius: 20,
                                ),
                              ],
                            ),

                            child: const Icon(
                              Icons.dashboard_customize_rounded,
                              color: Colors.white,
                              size: 45,
                            ),
                          ),
                          const SizedBox(height: 25),
                          Text(
                            "Welcome Back",
                            style: TextStyle(
                              color: textColor,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Welcome back! Please login to continue",
                            style: TextStyle(
                              color: subTextColor,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 35),
                          buildTextField(
                            controller: emailController,
                            hint: "Email Address",
                            icon: Icons.email_outlined,
                          ),
                          const SizedBox(height: 20),
                          buildPasswordField(),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              Checkbox(
                                value: true,
                                onChanged: (v) {},
                                activeColor: AppColors.primary(context),
                                materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                              ),
                              Text(
                                "Remember Me",
                                style: TextStyle(
                                  color: subTextColor,
                                  fontSize: 13,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  "Forgot Password?",

                                  style: TextStyle(
                                    color: subTextColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: loading ? null : login,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(18),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: Ink(
                                decoration: BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(18),
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primary(context),
                                      AppColors.secondary(context),
                                    ],
                                  ),
                                ),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: loading
                                      ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                      : const Text(
                                    "SIGN IN",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight:
                                      FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: borderColor,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  "OR CONTINUE WITH",
                                  style: TextStyle(
                                    color: subTextColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: borderColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,

                            children: [
                              socialButton(Icons.g_mobiledata),
                              socialButton(Icons.apple),
                              socialButton(Icons.facebook),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account?",
                                style: TextStyle(
                                  color: subTextColor,
                                ),
                              ),
                              TextButton(
                                onPressed: () {},
                                child: Text(
                                  "Sign Up",
                                  style: TextStyle(
                                    color:   AppColors.primary(context),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Builder(
      builder: (context) {
        Color textColor = AppColors.text(context);
        Color subTextColor = AppColors.subText(context);
        Color glassColor = AppColors.glass(context);
        Color borderColor = AppColors.border(context);
        return TextField(
          controller: controller,
          style: TextStyle(
            color: textColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: subTextColor,
            ),
            prefixIcon: Icon(
              icon,
              color: subTextColor,
            ),
            filled: true,
            fillColor: glassColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: borderColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color:   AppColors.primary(context),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget buildPasswordField() {
    return Builder(
      builder: (context) {
        Color textColor = AppColors.text(context);
        Color subTextColor = AppColors.subText(context);
        Color glassColor = AppColors.glass(context);
        Color borderColor = AppColors.border(context);
        return TextField(
          controller: passwordController,
          obscureText: obscure,
          style: TextStyle(
            color: textColor,
          ),
          decoration: InputDecoration(
            hintText: "Password",
            hintStyle: TextStyle(
              color: subTextColor,
            ),
            prefixIcon: Icon(
              Icons.lock_outline,
              color: subTextColor,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  obscure = !obscure;
                });
              },
              icon: Icon(
                obscure
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: subTextColor,
              ),
            ),
            filled: true,
            fillColor: glassColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: borderColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color:   AppColors.primary(context),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget socialButton(IconData icon) {
    return Builder(
      builder: (context) {
        Color glassColor = AppColors.glass(context);
        Color borderColor = AppColors.border(context);
        Color textColor = AppColors.text(context);
        return Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: glassColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Icon(
            icon,
            color: textColor,
            size: 30,
          ),
        );
      },
    );
  }
}