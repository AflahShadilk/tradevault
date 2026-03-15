import 'package:flutter/material.dart';

abstract class AppShadows {
  static const cardLow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const cardMedium = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 20, offset: Offset(0, 6)),
  ];
  static const neonBlue = [
    BoxShadow(color: Color(0x402979FF), blurRadius: 16, spreadRadius: 1),
  ];
  static const neonGreen = [
    BoxShadow(color: Color(0x4000FF9D), blurRadius: 12, spreadRadius: 1),
  ];
  static const neonRed = [
    BoxShadow(color: Color(0x40FF3B69), blurRadius: 12, spreadRadius: 1),
  ];
}