import 'package:flutter/material.dart';

class AppColors {

  // =====================================================
  // CHECK DARK MODE
  // =====================================================

  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness ==
        Brightness.dark;
  }

  // =====================================================
  // BACKGROUND COLOR
  // =====================================================

  static Color background(BuildContext context) {
    return isDark(context)
        ? const Color(0xff121212)
        : const Color(0xffF5F7FB);
  }

  // =====================================================
  // CARD COLOR
  // =====================================================

  static Color card(BuildContext context) {
    return isDark(context)
        ? const Color(0xff1E1E1E)
        : Colors.white;
  }

  // =====================================================
  // TEXT PRIMARY COLOR
  // =====================================================

  static Color textPrimary(BuildContext context) {
    return isDark(context)
        ? Colors.white
        : const Color(0xff111827);
  }

  // =====================================================
  // TEXT SECONDARY COLOR
  // =====================================================

  static Color textSecondary(BuildContext context) {
    return isDark(context)
        ? Colors.white70
        : const Color(0xff6B7280);
  }

  // =====================================================
  // TEXT COLOR
  // =====================================================

  static Color text(BuildContext context) {
    return textPrimary(context);
  }

  // =====================================================
  // SUB TEXT COLOR
  // =====================================================

  static Color subText(BuildContext context) {
    return textSecondary(context);
  }

  // =====================================================
  // PRIMARY COLOR
  // =====================================================

  static Color primary(BuildContext context) {
    return const Color(0xff7C3AED);
  }

  // =====================================================
  // SECONDARY COLOR
  // =====================================================

  static Color secondary(BuildContext context) {
    return const Color(0xff2563EB);
  }

  // =====================================================
  // TEXTFIELD COLOR
  // =====================================================

  static Color textField(BuildContext context) {
    return isDark(context)
        ? const Color(0xff2A2A2A)
        : const Color(0xffF7F8FA);
  }

  // =====================================================
  // BORDER COLOR
  // =====================================================

  static Color border(BuildContext context) {
    return isDark(context)
        ? Colors.white12
        : const Color(0xffE5E7EB);
  }

  // =====================================================
  // ICON COLOR
  // =====================================================

  static Color icon(BuildContext context) {
    return isDark(context)
        ? Colors.white70
        : Colors.black54;
  }

  // =====================================================
  // GLASS COLOR
  // =====================================================

  static Color glass(BuildContext context) {
    return isDark(context)
        ? Colors.white.withOpacity(0.08)
        : Colors.white.withOpacity(0.7);
  }
}