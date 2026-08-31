import 'package:flutter/material.dart';

class AppColors {
  // Pastel palette
  static const Color pastelPink = Color(0xFFF4C2C2);
  static const Color pastelBlue = Color(0xFFB5D8EB);
  static const Color pastelYellow = Color(0xFFF9E79F);
  static const Color pastelGreen = Color(0xFFB8E0D2);
  static const Color pastelPurple = Color(0xFFD5C6E0);
  static const Color pastelOrange = Color(0xFFF5CBA7);

  // Energy scale (1-5)
  static const Color energy1 = Color(0xFF4A4A4A);   // dark grey
  static const Color energy2 = Color(0xFFB0B0B0);   // light grey
  static const Color energy3 = Color(0xFFF9E79F);   // yellow
  static const Color energy4 = Color(0xFFF5CBA7);   // orange
  static const Color energy5 = Color(0xFF7BC47F);   // bright green

  // Sleep scale (1-5)
  static const Color sleep1 = Color(0xFF3D2C5B);    // dark purple
  static const Color sleep2 = Color(0xFF6B4E9B);    // purple
  static const Color sleep3 = Color(0xFF4A7FB5);    // blue
  static const Color sleep4 = Color(0xFF9FC5E8);    // light blue
  static const Color sleep5 = Color(0xFFF5E6B3);    // white/gold

  // Score ranges
  static const Color scoreCritical = Color(0xFFE57373); // red 0-25
  static const Color scoreLow = Color(0xFFFFB74D);      // orange 26-50
  static const Color scoreMedium = Color(0xFFFFF176);   // yellow 51-75
  static const Color scoreHigh = Color(0xFF81C784);     // green 76-100
}