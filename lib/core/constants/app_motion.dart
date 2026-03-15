import 'package:flutter/material.dart';

abstract class AppMotion {
  static const fast    = Duration(milliseconds: 150);
  static const normal  = Duration(milliseconds: 280);
  static const slow    = Duration(milliseconds: 480);
  static const xSlow  = Duration(milliseconds: 800);

  static const enterCurve  = Curves.easeOut;
  static const exitCurve   = Curves.easeIn;
  static const bounceCurve = Curves.elasticOut;
  static const springCurve = Curves.fastOutSlowIn;
}