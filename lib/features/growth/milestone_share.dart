import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../journey/journey_log.dart';

enum _Metric { practiceDays, responses, activities }

Map<_Metric, int> _metrics(HabitProgress progress) {
  return <_Metric, int>{
    _Metric.practiceDays: progress.weeklyPracticeDays,
    _Metric.responses: progress.practiced,
    _Metric.activities: progress.completedActivities.length,
  }..removeWhere((_, count) => count <= 0);
}

bool canShareMilestone(HabitProgress progress) =>
    !kIsWeb &&
    defaultTargetPlatform == TargetPlatform.iOS &&
    _metrics(progress).isNotEmpty;

Future<bool> showMilestoneShare(
  BuildContext context,
  HabitProgress progress,
) async {
  if (!canShareMilestone(progress)) return false;
  final shared = await Navigator.of(context).push<bool>(
    CupertinoPageRoute(builder: (_) => _MilestonePreview(_metrics(progress))),
  );
  return shared ?? false;
}

class _MilestonePreview extends StatefulWidget {
  const _MilestonePreview(this.metrics);

  final Map<_Metric, int> metrics;

  @override
  State<_MilestonePreview> createState() => _MilestonePreviewState();
}

class _MilestonePreviewState extends State<_MilestonePreview> {
  static const _share = MethodChannel('com.nailfree/photos');
  final _cardKey = GlobalKey();
  late var _metric = widget.metrics.keys.first;
  bool _busy = false;
  bool _failed = false;

  String _label(AppLocalizations text, _Metric metric) => switch (metric) {
        _Metric.practiceDays => text.milestonePracticeDays,
        _Metric.responses => text.milestoneResponses,
        _Metric.activities => text.milestoneActivities,
      };

  Future<void> _select() async {
    final text = AppLocalizations.of(context);
    final selected = await showCupertinoModalPopup<_Metric>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          for (final metric in widget.metrics.keys)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, metric),
              child: Text(_label(text, metric)),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(text.photoCancel),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      _metric = selected;
      _failed = false;
    });
  }

  Future<void> _shareCard() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null || boundary.size.isEmpty) throw StateError('card');
      final image = await boundary.toImage(
        pixelRatio: 1080 / boundary.size.width,
      );
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('card');
        if (!mounted) return;
        final shared = await _share.invokeMethod<bool>('shareMilestonePng', {
          'png':
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        });
        if (shared == true && mounted) Navigator.pop(context, true);
      } finally {
        image.dispose();
      }
    } on PlatformException {
      _reportError();
    } on MissingPluginException {
      _reportError();
    } on StateError {
      _reportError();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reportError() {
    if (mounted) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final value = NumberFormat.decimalPattern(text.localeName)
        .format(widget.metrics[_metric]!);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(text.milestoneTitle),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: RepaintBoundary(
                    key: _cardKey,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ColoredBox(
                        color: const Color(0xFFFAEDE3),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                CupertinoIcons.sparkles,
                                color: Color(0xFF994B39),
                                size: 28,
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    value,
                                    style: const TextStyle(
                                      color: Color(0xFF6D382C),
                                      fontSize: 84,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: [
                                        ui.FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  _label(text, _metric),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF5C4239),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'NailFree',
                                style: TextStyle(
                                    color: Color(0xFF6D382C), fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(text.milestonePrivacy, textAlign: TextAlign.center),
              if (widget.metrics.length > 1)
                CupertinoButton(
                  onPressed: _busy ? null : _select,
                  child: Text(text.milestoneChoose),
                )
              else
                const SizedBox(height: 14),
              CupertinoButton.filled(
                onPressed: _busy ? null : _shareCard,
                child: _busy
                    ? const CupertinoActivityIndicator()
                    : Text(text.milestoneShare),
              ),
              if (_failed)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(text.milestoneError),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
