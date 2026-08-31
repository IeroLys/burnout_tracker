import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

Color getScoreColor(int score) {
  if (score <= 25) return AppColors.scoreCritical;   // 0-25: красный
  if (score <= 50) return AppColors.scoreLow;        // 26-50: оранжевый
  if (score <= 75) return AppColors.scoreMedium;     // 51-75: жёлтый
  return AppColors.scoreHigh;                        // 76-100: зелёный
}