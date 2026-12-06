import 'package:flutter/cupertino.dart';

abstract final class AppTheme {
  static const barBackground = CupertinoDynamicColor.withBrightness(
    color: Color(0xEEFCF8F3),
    darkColor: Color(0xEE12100F),
  );

  static const glassSurface = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF2DED6),
    darkColor: Color(0xFF201A18),
  );

  static const glassBorder = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFDAC4BC),
    darkColor: Color(0xFF4A3933),
  );

  static CupertinoThemeData cupertinoTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return CupertinoThemeData(
      brightness: brightness,
      primaryColor: dark ? const Color(0xFFE7A99A) : const Color(0xFF8F4F40),
      primaryContrastingColor:
          dark ? const Color(0xFF261512) : CupertinoColors.white,
      scaffoldBackgroundColor:
          dark ? const Color(0xFF080706) : const Color(0xFFFCF8F3),
      barBackgroundColor:
          dark ? const Color(0xFF12100F) : const Color(0xFFFCF8F3),
      textTheme: CupertinoTextThemeData(
        textStyle: TextStyle(
            color: dark ? const Color(0xFFF5E8E1) : const Color(0xFF302420),
            fontSize: 17),
      ),
    );
  }
}
