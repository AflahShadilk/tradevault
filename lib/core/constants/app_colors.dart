import 'package:flutter/material.dart';

abstract class AppColors {
  // ── Backgrounds ─────────────────────────────────────────
  static const backgroundDeep   = Color(0xFF0B0E14); // Page background
  static const backgroundSurface = Color(0xFF161B22); // Card / sheet surface
  static const backgroundElevated = Color(0xFF1C2330); // Input, elevated card

  // ── Brand ───────────────────────────────────────────────
  static const accentBlue      = Color(0xFF2979FF); // Primary action, links
  static const accentBlueMuted = Color(0xFF1A3A7A); // Disabled / muted button

  // ── Financial Signals ───────────────────────────────────
  static const profitGreen     = Color(0xFF00FF9D); // Profit values, up arrows
  static const profitGreenMuted = Color(0xFF003D26); // Profit chip background
  static const lossRed         = Color(0xFFFF3B69); // Loss values, down arrows
  static const lossRedMuted    = Color(0xFF3D0016);  // Loss chip background

  // ── Text ────────────────────────────────────────────────
  static const textPrimary     = Color(0xFFF0F4FF); // Headings, main values
  static const textSecondary   = Color(0xFF8A9BBF); // Labels, captions
  static const textMuted       = Color(0xFF4A5568); // Placeholder, disabled

  // ── Borders & Dividers ──────────────────────────────────
  static const borderSubtle    = Color(0xFF252D3D); // Card border, divider
  static const borderFocus     = Color(0xFF2979FF); // Input focus ring

  // ── Semantic ────────────────────────────────────────────
  static const warning         = Color(0xFFFFB547);
  static const info            = Color(0xFF38BDF8);
}

abstract class AppColorsLight {
  static const backgroundDeep    = Color(0xFFF0F4FF);
  static const backgroundSurface = Color(0xFFFFFFFF);
  static const backgroundElevated = Color(0xFFE8EDF5);
  static const textPrimary       = Color(0xFF0B0E14);
  static const textSecondary     = Color(0xFF4A5568);
  static const borderSubtle      = Color(0xFFDDE3EE);
  // Financial signal colors remain identical — they are semantically fixed.
}