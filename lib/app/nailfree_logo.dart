import 'package:flutter/cupertino.dart';

import '../l10n/app_localizations.dart';

class NailFreeLogo extends StatelessWidget {
  const NailFreeLogo.wordmark({super.key, this.height = 36}) : wordmark = true;

  const NailFreeLogo.mark({super.key, required this.height}) : wordmark = false;

  final bool wordmark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final variant = dark ? 'dark' : 'light';
    final shape = wordmark ? 'wordmark' : 'mark';
    return Image.asset(
      'assets/brand/${shape}_$variant.png',
      height: height,
      width: wordmark ? height * 2.76 : height,
      fit: BoxFit.contain,
      semanticLabel: wordmark ? AppLocalizations.of(context).appTitle : null,
      excludeFromSemantics: !wordmark,
    );
  }
}
