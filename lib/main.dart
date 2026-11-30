import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:project_tracker/screens/auth/login_screen.dart';
import 'package:project_tracker/screens/auth/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // =========================================================
  // ACCESS FROM ANY SCREEN
  // =========================================================

  static _MyAppState of(BuildContext context) {
    return context.findAncestorStateOfType<_MyAppState>()!;
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  // =========================================================
  // DARK MODE VARIABLE
  // =========================================================

  bool darkMode = false;

  // =========================================================
  // CHANGE THEME FUNCTION
  // =========================================================

  void toggleTheme(bool value) {

    setState(() {

      darkMode = value;

    });
  }

  @override
  Widget build(BuildContext context) {

    return GetMaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'CRM App',

      // =====================================================
      // THEME MODE
      // =====================================================

      themeMode:
      darkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      // =====================================================
      // LIGHT THEME
      // =====================================================

      theme: ThemeData(

        brightness: Brightness.light,

        primarySwatch: Colors.blue,

        fontFamily: 'Roboto',

        scaffoldBackgroundColor:
        const Color(0xffF5F7FB),

        cardColor: Colors.white,

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),

      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor:
        const Color(0xff121212),
        cardColor: const Color(0xff1E1E1E),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xff1E1E1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const SplashScreen(),
      // home: const SplashScreen(),
    );
  }
}