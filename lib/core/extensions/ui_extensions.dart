import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension SizedBoxNumExt on num {
  SizedBox get hBox => SizedBox(height: toDouble());
  SizedBox get wBox => SizedBox(width: toDouble());
}

extension PaddingWidgetExt on Widget {
  Padding padAll(double padding) =>
      Padding(padding: EdgeInsets.all(padding), child: this);
  Padding padH(double padding) =>
      Padding(padding: EdgeInsets.symmetric(horizontal: padding), child: this);
  Padding padV(double padding) =>
      Padding(padding: EdgeInsets.symmetric(vertical: padding), child: this);
  Padding padOnly({double left = 0, double top = 0, double right = 0, double bottom = 0}) =>
      Padding(padding: EdgeInsets.only(left: left, top: top, right: right, bottom: bottom), child: this);
}

extension BuildContextExt on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
}

extension StringExt on String {
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
  
  String get symbolAvatar => length > 3 ? substring(0, 3) : this;
}

extension DateTimeExt on DateTime {
  String get timeLabel => DateFormat('hh:mm a').format(this);
  String get dateLabel => DateFormat('dd MMM yyyy').format(this);
  String get dateTimeLabel => DateFormat('dd MMM · hh:mm').format(this);
}

extension DoubleExt on double {
  String get asCurrency {
    final absVal = abs();
    final sign = this >= 0 ? '+' : '-';
    return '$sign\$${absVal.toStringAsFixed(2)}';
  }
  
  String get asPercent => '${(this * 100).toStringAsFixed(1)}%';
}
