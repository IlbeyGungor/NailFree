import 'package:flutter/cupertino.dart';

import '../domain/quiz_copy.dart';

class HandMap extends StatelessWidget {
  const HandMap(
      {required this.selected,
      required this.onToggle,
      this.activeFinger,
      super.key});

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  final String? activeFinger;

  static Iterable<String> get fingerIds sync* {
    for (final side in ['left', 'right']) {
      for (final finger in fingers) {
        yield '${side}_$finger';
      }
    }
  }

  static const fingers = ['thumb', 'index', 'middle', 'ring', 'pinky'];

  @override
  Widget build(BuildContext context) {
    final left = _Hand(
      side: 'left',
      selected: selected,
      activeFinger: activeFinger,
      onToggle: onToggle,
    );
    final right = _Hand(
      side: 'right',
      selected: selected,
      activeFinger: activeFinger,
      onToggle: onToggle,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 480) {
          return Center(
            child: Column(children: [left, const SizedBox(height: 12), right]),
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [left, right],
        );
      },
    );
  }
}

class _Hand extends StatelessWidget {
  const _Hand({
    required this.side,
    required this.selected,
    required this.onToggle,
    required this.activeFinger,
  });

  final String side;
  final String? activeFinger;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final left = side == 'left';
    final label = quizText(context, side);
    final accent = CupertinoTheme.of(context).primaryColor;
    final silhouette = CupertinoDynamicColor.resolve(
      const CupertinoDynamicColor.withBrightness(
        color: Color(0xffefd7cf),
        darkColor: Color(0xff543830),
      ),
      context,
    );

    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 232),
          child: LayoutBuilder(builder: (context, constraints) {
            final slot = constraints.maxWidth / 5;
            return SizedBox(
              width: constraints.maxWidth,
              height: 153,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HandPainter(
                          left: left, color: silhouette, outline: accent),
                    ),
                  ),
                  for (var index = 0; index < HandMap.fingers.length; index++)
                    Positioned(
                      left: (left ? index : 4 - index) * slot,
                      top: const [57.0, 17.0, 4.0, 14.0, 35.0][index],
                      child: Builder(
                        builder: (context) {
                          final finger = HandMap.fingers[index];
                          final id = '${side}_$finger';
                          final active =
                              selected.contains('all') || selected.contains(id);
                          return Semantics(
                            button: true,
                            selected: activeFinger == null
                                ? active
                                : activeFinger == id,
                            label: '$label, ${quizText(context, finger)}',
                            child: CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: () => onToggle(id),
                              child: ExcludeSemantics(
                                child: Container(
                                  width: slot,
                                  height: 44,
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 25,
                                    height: 31,
                                    decoration: BoxDecoration(
                                      color: active ? accent : silhouette,
                                      borderRadius: BorderRadius.circular(9),
                                      border: Border.all(
                                        color: accent,
                                        width: activeFinger == id ? 3 : 1,
                                      ),
                                      boxShadow: activeFinger == id
                                          ? [
                                              BoxShadow(
                                                  color: accent.withValues(
                                                      alpha: 0.35),
                                                  spreadRadius: 2)
                                            ]
                                          : null,
                                    ),
                                    child: active
                                        ? Icon(
                                            CupertinoIcons.check_mark,
                                            size: 15,
                                            color: CupertinoTheme.of(context)
                                                .primaryContrastingColor,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HandPainter extends CustomPainter {
  const _HandPainter(
      {required this.left, required this.color, required this.outline});

  final bool left;
  final Color color;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 232, size.height / 153);
    if (!left) {
      canvas.translate(232, 0);
      canvas.scale(-1, 1);
    }
    final hand = Path()
      ..moveTo(84, 150)
      ..cubicTo(64, 144, 45, 136, 28, 122)
      ..cubicTo(6, 105, 3, 83, 13, 75)
      ..cubicTo(22, 68, 34, 75, 43, 87)
      ..lineTo(47, 42)
      ..cubicTo(49, 16, 86, 15, 88, 42)
      ..lineTo(90, 67)
      ..lineTo(94, 29)
      ..cubicTo(97, 3, 135, 2, 137, 29)
      ..lineTo(138, 64)
      ..lineTo(141, 38)
      ..cubicTo(143, 13, 178, 14, 181, 39)
      ..lineTo(183, 75)
      ..lineTo(187, 56)
      ..cubicTo(191, 35, 223, 35, 224, 60)
      ..cubicTo(228, 107, 213, 137, 165, 150)
      ..close();
    canvas.drawPath(hand, Paint()..color = color);
    canvas.drawPath(
      hand,
      Paint()
        ..color = outline.withValues(alpha: 0.36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final crease = Path()
      ..moveTo(61, 104)
      ..quadraticBezierTo(89, 98, 103, 121)
      ..moveTo(113, 96)
      ..quadraticBezierTo(147, 84, 178, 97);
    canvas.drawPath(
      crease,
      Paint()
        ..color = outline.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) {
    return left != oldDelegate.left ||
        color != oldDelegate.color ||
        outline != oldDelegate.outline;
  }
}
