import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static TextStyle eyebrow(Color color) => TextStyle(
        color: color,
        fontSize: 11,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
      );

  static TextStyle pageTitle(Color color) => TextStyle(
        color: color,
        fontSize: 30,
        height: 1,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
      );

  static TextStyle cardTitle(Color color) => TextStyle(
        color: color,
        fontSize: 18,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      );

  static TextStyle body(Color color) => TextStyle(
        color: color,
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w500,
      );

  static TextStyle data(Color color) => TextStyle(
        color: color,
        fontSize: 13,
        height: 1.35,
        fontWeight: FontWeight.w600,
        fontFamily: 'monospace',
      );
}
