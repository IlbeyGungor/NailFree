import 'package:flutter/cupertino.dart';

import '../domain/quiz_copy.dart';

class HandMap extends StatelessWidget {
  const HandMap({required this.selected, required this.onToggle, super.key});

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  static const fingers = ['thumb', 'index', 'middle', 'ring', 'pinky'];

  @override
  Widget build(BuildContext context) {
    final left = _Hand(
      side: 'left',
      selected: selected,
      onToggle: onToggle,
    );
    final right = _Hand(
      side: 'right',
      selected: selected,
      onToggle: onToggle,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 460) {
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
  });

  final String side;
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
        SizedBox(
          width: 232,
          height: 153,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _HandPainter(left: left, color: silhouette),
                ),
              ),
              for (var index = 0; index < HandMap.fingers.length; index++)
                Positioned(
                  left: (left ? index : 4 - index) * 44.0 + 6,
                  top: const [57.0, 17.0, 4.0, 14.0, 35.0][index],
                  child: Builder(
                    builder: (context) {
                      final finger = HandMap.fingers[index];
                      final id = '${side}_$finger';
                      final active =
                          selected.contains('all') || selected.contains(id);
                      return Semantics(
                        button: true,
                        selected: active,
                        label: '$label, ${quizText(context, finger)}',
                        child: CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => onToggle(id),
                          child: ExcludeSemantics(
                            child: Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              child: Container(
                                width: 25,
                                height: 31,
                                decoration: BoxDecoration(
                                  color: active ? accent : silhouette,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: accent, width: 1.5),
                                ),
                                child: active
                                    ? const Icon(
                                        CupertinoIcons.check_mark,
                                        size: 15,
                                        color: CupertinoColors.white,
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
        ),
      ],
    );
  }
}

class _HandPainter extends CustomPainter {
  const _HandPainter({required this.left, required this.color});

  final bool left;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (!left) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final paint = Paint()..color = color;
    final fingers = [
      const Rect.fromLTWH(10, 58, 36, 69),
      const Rect.fromLTWH(54, 19, 36, 99),
      const Rect.fromLTWH(98, 6, 36, 106),
      const Rect.fromLTWH(142, 16, 36, 97),
      const Rect.fromLTWH(186, 36, 36, 82),
    ];
    for (final finger in fingers) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(finger, const Radius.circular(17)),
        paint,
      );
    }
    final palm = Path()
      ..moveTo(22, 86)
      ..quadraticBezierTo(66, 70, 212, 72)
      ..quadraticBezierTo(220, 100, 203, 121)
      ..quadraticBezierTo(185, 143, 166, 147)
      ..lineTo(75, 147)
      ..quadraticBezierTo(47, 145, 22, 119)
      ..close();
    canvas.drawPath(palm, paint);
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) {
    return left != oldDelegate.left || color != oldDelegate.color;
  }
}
