import 'package:flutter/material.dart';
import 'package:responsive_display/responsive_display.dart';

abstract class AppTypography {
  // Display — large metric numbers
  static const displayXL = TextStyle(fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1.5);
  static const displayL  = TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.0);

  // Heading
  static const headingL  = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static const headingM  = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3);
  static const headingS  = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);

  // Body
  static const bodyL     = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6);
  static const bodyM     = TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.6);

  // Label / Caption
  static const labelM    = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.4);
  static const caption   = TextStyle(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.3);

  // Monospace — prices, times, ticket IDs
  static const mono      = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13, fontWeight: FontWeight.w400);
  static const monoMedium = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13, fontWeight: FontWeight.w600);

  // Responsive Typography helpers
  static TextStyle headline(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveValue<double>(context, small: 22, medium: 26, large: 30).value,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    );
  }

  static TextStyle metric(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveValue<double>(context, small: 28, medium: 34, large: 40).value,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}