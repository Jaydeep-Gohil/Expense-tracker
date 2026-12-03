import 'package:expense_tracker/constants/color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  static String? get fontFamily => GoogleFonts.jetBrainsMono().fontFamily;

  static TextStyle get heading1 => GoogleFonts.jetBrainsMono(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: BrandColor.brand1,
  );

  static TextStyle get heading2 => GoogleFonts.jetBrainsMono(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: BrandColor.brand1,
  );

  static TextStyle get body => GoogleFonts.jetBrainsMono(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Gray_palette.gray7,
  );

  static TextStyle get label => GoogleFonts.jetBrainsMono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Gray_palette.gray7,
  );

  static TextStyle get button => GoogleFonts.jetBrainsMono(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}