import 'package:flutter/cupertino.dart';

abstract final class AppTheme {
  static const CupertinoDynamicColor barBackground =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xC7FFFFFF),
    darkColor: Color(0xC71C1C1E),
  );

  static const CupertinoDynamicColor glassSurface =
      CupertinoDynamicColor.withBrightness(
    color: Color(0xB8F9F9FB),
    darkColor: Color(0xB82C2C2E),
  );

  static const CupertinoDynamicColor glassBorder =
      CupertinoDynamicColor.withBrightness(
    color: Color(0x26000000),
    darkColor: Color(0x2EFFFFFF),
  );

  static CupertinoThemeData cupertinoTheme(Brightness brightness) {
    return CupertinoThemeData(
      brightness: brightness,
      primaryColor: CupertinoColors.systemBlue,
      scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
      barBackgroundColor: barBackground,
    );
  }
}
