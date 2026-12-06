import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../../l10n/app_localizations.dart';

const journeyContexts = [
  'work',
  'study',
  'tv',
  'phone',
  'stress',
  'boredom',
  'concentration',
  'edge',
  'meeting',
  'commute',
];

const journeyAlternatives = [
  'object',
  'lap',
  'fist',
  'relax',
  'file',
  'activity'
];

List<String> alternativeSuggestions(
  String? context,
  Iterable<String> favorites,
  Iterable<String> programChoices,
) {
  final suggestions = switch (context) {
    'edge' => ['file', 'relax'],
    'boredom' || 'tv' => ['object', 'activity'],
    'work' || 'study' || 'meeting' => ['lap', 'relax'],
    'phone' || 'stress' => ['relax', 'fist'],
    'commute' => ['relax', 'lap'],
    _ => ['relax', 'lap'],
  };
  return <String>{
    ...suggestions,
    ...favorites.where(journeyAlternatives.contains),
    ...programChoices.where(journeyAlternatives.contains),
    ...journeyAlternatives,
  }.toList();
}

extension JourneyLocalizations on AppLocalizations {
  String labelForContext(String? id) => switch (id) {
        'work' => journeyWork,
        'study' => journeyStudy,
        'tv' => journeyTv,
        'phone' => journeyPhone,
        'stress' => journeyStress,
        'boredom' => journeyBoredom,
        'concentration' => journeyConcentration,
        'edge' => journeyEdge,
        'meeting' => journeyMeeting,
        'commute' => journeyCommute,
        _ => journeyNoContext,
      };

  String labelForAlternative(String id) => switch (id) {
        'object' => journeyObject,
        'lap' => journeyLap,
        'fist' => journeyFist,
        'relax' => journeyRelax,
        'file' => journeyFile,
        _ => journeyHandActivity,
      };

  String instructionsForAlternative(String id) => switch (id) {
        'object' => journeyObjectHint,
        'lap' => journeyLapHint,
        'fist' => journeyFistHint,
        'relax' => journeyRelaxHint,
        'file' => journeyFileHint,
        _ => journeyActivityHint,
      };

  String labelForGoal(String id) => switch (id) {
        '7' => journeySevenGoal,
        '30' => journeyThirtyGoal,
        '90' => journeyNinetyGoal,
        'reduce' => journeyBiteLessGoal,
        'stop' => journeyStopGoal,
        _ => journeyNoticeGoal,
      };
}

Color journeyInk(BuildContext context) =>
    CupertinoColors.label.resolveFrom(context);
Color journeyMuted(BuildContext context) =>
    CupertinoColors.secondaryLabel.resolveFrom(context);
Color journeyAccent(BuildContext context) =>
    CupertinoTheme.of(context).primaryColor;

Color journeySurface(BuildContext context) =>
    const CupertinoDynamicColor.withBrightness(
      color: Color(0xFFFFFDF9),
      darkColor: Color(0xFF171A17),
    ).resolveFrom(context);

Color journeyLine(BuildContext context) =>
    const CupertinoDynamicColor.withBrightness(
      color: Color(0xFFE7DCD1),
      darkColor: Color(0xFF343A34),
    ).resolveFrom(context);

TextStyle journeyTitleStyle(BuildContext context, {double size = 23}) =>
    TextStyle(
      color: journeyInk(context),
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    );

TextStyle journeyBodyStyle(BuildContext context, {double size = 15}) =>
    TextStyle(color: journeyMuted(context), fontSize: size, height: 1.4);

class JourneySection extends StatelessWidget {
  const JourneySection({
    required this.title,
    required this.children,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: journeyTitleStyle(context, size: 20)),
        ),
        if (subtitle case final text?) ...[
          const SizedBox(height: 4),
          Text(text, style: journeyBodyStyle(context)),
        ],
        const SizedBox(height: 10),
        ...children,
      ],
    );
  }
}

class JourneyCard extends StatelessWidget {
  const JourneyCard({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: journeySurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: journeyLine(context)),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class JourneyTile extends StatelessWidget {
  const JourneyTile({
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.selected = false,
    super.key,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? journeyAccent(context) : journeyInk(context);
    return Semantics(
      selected: selected ? true : null,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        child: JourneyCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon case final iconData?) ...[
                Icon(iconData, size: 21, color: foreground),
                const SizedBox(width: 11),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle case final text?) ...[
                      const SizedBox(height: 3),
                      Text(text, style: journeyBodyStyle(context, size: 14)),
                    ],
                  ],
                ),
              ),
              if (onPressed != null) ...[
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? CupertinoIcons.check_mark
                      : CupertinoIcons.chevron_right,
                  size: 14,
                  color: journeyMuted(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class JourneyRing extends StatelessWidget {
  const JourneyRing({
    required this.value,
    required this.child,
    this.size = 82,
    super.key,
  });

  final double value;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          value: value.clamp(0, 1).toDouble(),
          track: journeyLine(context),
          foreground: journeyAccent(context),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.track,
    required this.foreground,
  });

  final double value;
  final Color track;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide >= 120 ? 8.0 : 5.0;
    final ring = (Offset.zero & size).deflate(stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawOval(ring, paint);
    if (value == 0) return;
    paint.color = foreground;
    canvas.drawArc(ring, -math.pi / 2, 2 * math.pi * value, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      value != oldDelegate.value ||
      track != oldDelegate.track ||
      foreground != oldDelegate.foreground;
}

Future<String?> chooseJourneyOption(
  BuildContext context, {
  required String title,
  required List<String> options,
  required String Function(String) label,
}) {
  final l10n = AppLocalizations.of(context);
  return showCupertinoModalPopup<String>(
    context: context,
    builder: (context) => CupertinoActionSheet(
      title: Text(title),
      actions: [
        for (final option in options)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, option),
            child: Text(label(option)),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(context),
        child: Text(l10n.journeyCancel),
      ),
    ),
  );
}
