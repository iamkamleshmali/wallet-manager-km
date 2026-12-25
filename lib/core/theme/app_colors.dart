import 'package:flutter/material.dart';

class AppColors {
  // Dark-Mode Fluid Glass Theme
  static const Color darkBackground = Color(0xFF090D16);
  static const Color darkBackgroundDeep = Color(0xFF060911);
  static const Color darkCard = Color(0xFF111827);
  static const Color darkCardElevated = Color(0xFF182235);
  static const Color darkBorder = Color(0x1FFFFFFF);
  static const Color darkDivider = Color(0x14FFFFFF);

  // Frosted Glass Tokens
  static const Color glassSurface = Color(0x0FFFFFFF); // 6% white
  static const Color glassSurfaceElevated = Color(0x17FFFFFF); // 9% white
  static const Color glassBorder = Color(0x1FFFFFFF); // 12% white
  static const Color accentSky = Color(0xFF38BDF8);
  static const Color accentIndigo = Color(0xFF818CF8);
  static const Color accentPink = Color(0xFFF472B6);

  // Light Mode Theme Alternative
  static const Color lightBackground = Color(0xFFF3F5F9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E6EF);
  static const Color lightDivider = Color(0xFFE9ECF3);

  // Financial Semantics
  static const Color expense = Color(0xFFF472B6); // Soft Neon Rose / Pink
  static const Color expenseLight = Color(0xFFFB7185);
  static const Color expenseDim = Color(0x24F472B6);

  static const Color income = Color(0xFF34D399); // Crisp Emerald
  static const Color incomeLight = Color(0xFF6EE7B7);
  static const Color incomeDim = Color(0x2434D399);

  static const Color transfer = Color(0xFF818CF8); // Soft Indigo
  static const Color transferDim = Color(0x24818CF8);

  static const Color asset = Color(0xFF38BDF8);
  static const Color liability = Color(0xFFFB7185);
  static const Color netWorth = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);

  // Text & Icons
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  static const Color textPrimaryLight = Color(0xFF14171F);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textMutedLight = Color(0xFF9CA3AF);

  // Badge indicators
  static const Color sundayBadge = Color(0xFFFF5E57);
  static const Color saturdayBadge = Color(0xFF2E86DE);

  // Category Colors Palette
  static const List<Color> categoryPalette = [
    Color(0xFFFF5E57), // Food / Dining
    Color(0xFFFECA57), // Shopping
    Color(0xFF48DBFB), // Transport
    Color(0xFF1DD1A1), // Salary / Income
    Color(0xFF5f27cd), // Entertainment
    Color(0xFFFF9FF3), // Health / Medical
    Color(0xFF00D2D3), // Bills / Utilities
    Color(0xFF54A0FF), // Education
    Color(0xFFFF6B6B), // Housing / Rent
    Color(0xFFC8D6E5), // Other
  ];
}
