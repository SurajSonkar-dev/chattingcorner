import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF075E54);
  static const Color primaryDark = Color(0xFF054D44);
  static const Color accent = Color(0xFF25D366);
  static const Color tealLight = Color(0xFF128C7E);

  static const Color scaffold = Color(0xFFF7F8FA);
  static const Color chatBackground = Color(0xFFECE5DD);
  static const Color card = Colors.white;

  static const Color myBubble = Color(0xFFDCF8C6);
  static const Color otherBubble = Colors.white;

  static const Color textDark = Color(0xFF111B21);
  static const Color textGrey = Color(0xFF667781);
  static const Color textLight = Color(0xFF8696A0);

  static const Color online = Color(0xFF25D366);
  static const Color error = Color(0xFFE53935);
  static const Color divider = Color(0xFFE9EDEF);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF075E54), Color(0xFF128C7E)],
  );
}