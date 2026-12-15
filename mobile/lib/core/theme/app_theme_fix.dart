import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Atualizando AppColors no arquivo de fix para incluir a cor necessária
class AppColors {
  static const Color primary = Color(0xFF0052FF);
  static const Color primaryLight = Color(0xFFE6EEFF);
  static const Color textHigh = Color(0xFF1A1A1A);
  static const Color textMedium = Color(0xFF666666);
  static const Color textLow = Color(0xFF999999);
  static const Color white = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF28A745); // Adicionado
}

class AppTheme {
  static final _textTheme = TextTheme(
    headlineMedium: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textHigh),
    headlineSmall: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textHigh),
    titleLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textHigh),
    titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textMedium),
    bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.normal, color: AppColors.textMedium),
    bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textMedium),
    bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.normal, color: AppColors.textLow),
    labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textLow),
  );

  static TextStyle get headlineMedium => _textTheme.headlineMedium!;
  static TextStyle get headlineSmall => _textTheme.headlineSmall!;
  static TextStyle get titleLarge => _textTheme.titleLarge!;
  static TextStyle get titleMedium => _textTheme.titleMedium!;
  static TextStyle get bodyLarge => _textTheme.bodyLarge!;
  static TextStyle get bodyMedium => _textTheme.bodyMedium!;
  static TextStyle get bodySmall => _textTheme.bodySmall!;
  static TextStyle get labelSmall => _textTheme.labelSmall!;
}
