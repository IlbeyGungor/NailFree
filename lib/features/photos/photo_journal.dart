import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

const _photos = MethodChannel('com.nailfree/photos');

bool get _supportsPhotos =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

Future<void> importProgressPhoto({
  required bool camera,
  String hand = 'unspecified',
}) async {
  await _photos
      .invokeMethod<Object?>('import', {'camera': camera, 'hand': hand});
}

Future<void> deleteAllProgressPhotos() async {
  if (_supportsPhotos) {
    await _photos.invokeMethod<void>('deleteAll');
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }
}

Future<String?> pickProgressPhoto(BuildContext context) async {
  if (!_supportsPhotos) return null;
  final entries = await _listPhotos();
  if (!context.mounted || entries.isEmpty) return null;
  return Navigator.of(context).push<String>(
    CupertinoPageRoute(
      builder: (context) => _LinkPhotoScreen(entries: entries),
    ),
  );
}

Future<List<_Photo>> _listPhotos() async {
  final entries = await _photos.invokeListMethod<Map<Object?, Object?>>(
    'list',
  );
  return (entries ?? []).map(_Photo.fromMap).toList();
}

Future<bool> viewProgressPhoto(BuildContext context, String id) async {
  if (!_supportsPhotos) return false;
  final entries = await _listPhotos();
  if (!context.mounted) return false;
  for (final entry in entries) {
    if (entry.id != id) continue;
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(
        builder: (context) => CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: Text(_formatDate(context, entry.date)),
          ),
          child: SafeArea(
            child: Center(
              child: InteractiveViewer(child: _PhotoImage(entry.file)),
            ),
          ),
        ),
      ),
    );
    return true;
  }
  return false;
}

Future<void> shareNailFreeText(String text) async {
  await _photos.invokeMethod<bool>('shareText', {'text': text});
}

class _Photo {
  const _Photo({
    required this.id,
    required this.file,
    required this.date,
    required this.hand,
  });

  factory _Photo.fromMap(Map<Object?, Object?> data) {
    return _Photo(
      id: data['id']! as String,
      file: File(data['file']! as String),
      date: DateTime.fromMillisecondsSinceEpoch(
        ((data['date']! as num) * 1000).round(),
      ),
      hand: data['hand']! as String,
    );
  }

  final String id;
  final File file;
  final DateTime date;
  final String hand;
}

String _formatDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).format(date);
}

String _handName(AppLocalizations strings, String hand) {
  return switch (hand) {
    'left' => strings.photoHandLeft,
    'right' => strings.photoHandRight,
    'both' => strings.photoHandBoth,
    _ => strings.photoHandUnspecified,
  };
}

String _photoError(AppLocalizations strings, Object error) {
  if (error is PlatformException) {
    return switch (error.code) {
      'cameraDenied' => strings.photoCameraDenied,
      'cameraUnavailable' => strings.photoCameraUnavailable,
      _ => strings.photoError,
    };
  }
  return strings.photoError;
}

class PhotoJournalScreen extends StatefulWidget {
  const PhotoJournalScreen({
    super.key,
    this.onPhotoFeatureUsed,
    this.onComparisonShared,
    this.onVideoShared,
  });

  final VoidCallback? onPhotoFeatureUsed;
  final VoidCallback? onComparisonShared;
  final VoidCallback? onVideoShared;

  @override
  State<PhotoJournalScreen> createState() => _PhotoJournalScreenState();
}

class _PhotoJournalScreenState extends State<PhotoJournalScreen> {
  static const _hands = ['unspecified', 'left', 'right', 'both'];

  List<_Photo> _entries = [];
  final Set<String> _selected = {};
  bool _loading = true;
  bool _adding = false;
  bool _selecting = false;
  Object? _loadError;
  String _hand = 'unspecified';

  @override
  void initState() {
    super.initState();
    if (_supportsPhotos) {
      _load();
    } else {
      _loading = false;
    }
  }

  Future<void> _load() async {
    try {
      final entries = await _listPhotos();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _selected.retainAll(entries.map((entry) => entry.id).toSet());
        _loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  Future<void> _showError(Object error) async {
    if (!mounted) return;
    final strings = AppLocalizations.of(context);
    await showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        content: Text(_photoError(strings, error)),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.photoDone),
          ),
        ],
      ),
    );
  }

  Future<void> _add() async {
    final strings = AppLocalizations.of(context);
    final choice = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(strings.photoAdd),
        message: Text(strings.photoFraming),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.photoCamera),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.photoLibrary),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.photoCancel),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    setState(() => _adding = true);
    try {
      final newEntry = await _photos.invokeMethod<Object?>('import', {
        'camera': choice,
        'hand': _hand,
      });
      if (newEntry != null && mounted) {
        widget.onPhotoFeatureUsed?.call();
        await _load();
      }
    } catch (error) {
      await _showError(error);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _remove(_Photo photo) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(strings.photoDelete),
        content: Text(strings.photoDeleteConfirm),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.photoCancel),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, true),
            isDestructiveAction: true,
            child: Text(strings.photoDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _photos.invokeMethod<void>('remove', {'id': photo.id});
      final image = FileImage(photo.file);
      await image.evict();
      await ResizeImage.resizeIfNeeded(480, null, image).evict();
      await _load();
    } catch (error) {
      await _showError(error);
    }
  }

  Future<void> _details(_Photo photo) async {
    final choice = await Navigator.of(context).push<Object>(
      CupertinoPageRoute(
        builder: (context) => _PhotoDetails(photo: photo),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'remove') {
      await _remove(photo);
      return;
    }
    try {
      if (choice is DateTime) {
        await _photos.invokeMethod<void>('setDate', {
          'id': photo.id,
          'date': choice.millisecondsSinceEpoch / 1000,
        });
      } else {
        await _photos.invokeMethod<void>('setHand', {
          'id': photo.id,
          'hand': choice,
        });
      }
      await _load();
    } catch (error) {
      await _showError(error);
    }
  }

  List<_Photo> get _currentEntries => _hand == 'unspecified'
      ? _entries
      : _entries.where((photo) => photo.hand == _hand).toList();

  void _toggleSelection(String id) {
    setState(() {
      if (_selected.remove(id)) return;
      if (_selected.length < 18) _selected.add(id);
    });
  }

  void _selectPeriod(int days) {
    final entries = _currentEntries;
    if (entries.isEmpty) return;
    final cutoff = entries.first.date.subtract(Duration(days: days));
    final eligible = entries.where((photo) => !photo.date.isBefore(cutoff));
    final selected = eligible.toList();
    // Keep the first and last check-in and evenly sample between them.
    final count = math.min(selected.length, 18);
    setState(() {
      _selected.clear();
      for (var index = 0; index < count; index++) {
        final position = count == 1
            ? 0
            : (index * (selected.length - 1) / (count - 1)).round();
        _selected.add(selected[position].id);
      }
    });
  }

  Future<void> _compare() async {
    final entries = _entries
        .where((photo) => _selected.contains(photo.id))
        .toList()
        .reversed
        .toList();
    if (entries.length < 2) return;
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(
        builder: (context) => _ComparisonScreen(
          photos: entries,
          onComparisonShared: widget.onComparisonShared,
          onVideoShared: widget.onVideoShared,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final entries = _currentEntries;
    final muted = CupertinoColors.secondaryLabel.resolveFrom(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(strings.photoTitle),
        trailing: entries.isEmpty
            ? null
            : CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => setState(() {
                  _selecting = !_selecting;
                  _selected.clear();
                }),
                child:
                    Text(_selecting ? strings.photoDone : strings.photoSelect),
              ),
      ),
      child: SafeArea(
        child: !_supportsPhotos
            ? Center(child: Text(strings.photoUnsupported))
            : CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList.list(
                      children: [
                        Text(strings.photoLocal,
                            style: TextStyle(color: muted)),
                        const SizedBox(height: 14),
                        CupertinoButton.filled(
                          onPressed: _adding ? null : _add,
                          child: _adding
                              ? const CupertinoActivityIndicator()
                              : Text(strings.photoAdd),
                        ),
                        const SizedBox(height: 12),
                        CupertinoSlidingSegmentedControl<String>(
                          groupValue: _hand,
                          children: {
                            'unspecified': Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(strings.photoHandAll),
                            ),
                            for (final hand in _hands.skip(1))
                              hand: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(_handName(strings, hand)),
                              ),
                          },
                          onValueChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _hand = value;
                              _selected.clear();
                            });
                          },
                        ),
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: CupertinoActivityIndicator(),
                          )
                        else if (_loadError case final error?)
                          CupertinoButton(
                            onPressed: _load,
                            child: Text(
                              '${_photoError(strings, error)} ${strings.photoRetry}',
                            ),
                          )
                        else if (entries.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              children: [
                                Icon(
                                  CupertinoIcons.photo_on_rectangle,
                                  size: 44,
                                  color: muted,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _entries.isEmpty
                                      ? strings.photoEmpty
                                      : strings.photoEmptyFilter,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        else ...[
                          if (_selecting) ...[
                            const SizedBox(height: 12),
                            Text(strings.photoSelectPrompt),
                            Wrap(
                              children: [
                                for (final days in [7, 14, 30, 90])
                                  CupertinoButton(
                                    padding: const EdgeInsets.all(8),
                                    onPressed: () => _selectPeriod(days),
                                    child: Text(strings.photoPeriod(days)),
                                  ),
                              ],
                            ),
                            CupertinoButton.filled(
                              onPressed: _selected.length < 2 ? null : _compare,
                              child: Text(
                                  strings.photoCompareCount(_selected.length)),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  if (entries.isNotEmpty)
                    SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final textSize =
                            MediaQuery.textScalerOf(context).scale(15);
                        final columns = textSize > 24
                            ? 1
                            : constraints.crossAxisExtent > 640
                                ? 3
                                : 2;
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          sliver: SliverGrid.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: columns == 1 ? 1.4 : 0.9,
                            ),
                            itemCount: entries.length,
                            itemBuilder: (context, index) {
                              final photo = entries[index];
                              return _PhotoTile(
                                key: ValueKey(photo.id),
                                photo: photo,
                                selecting: _selecting,
                                selected: _selected.contains(photo.id),
                                onTap: () => _selecting
                                    ? _toggleSelection(photo.id)
                                    : _details(photo),
                              );
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
      ),
    );
  }
}

class _LinkPhotoScreen extends StatelessWidget {
  const _LinkPhotoScreen({required this.entries});
  final List<_Photo> entries;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(strings.photoLibrary)),
      child: SafeArea(
        child: ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return CupertinoListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: _PhotoImage(entry.file, thumbnail: true),
              ),
              title: Text(_formatDate(context, entry.date)),
              subtitle: Text(_handName(strings, entry.hand)),
              onTap: () => Navigator.pop(context, entry.id),
            );
          },
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.photo,
    required this.selecting,
    required this.selected,
    required this.onTap,
  });

  final _Photo photo;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final label =
        '${_formatDate(context, photo.date)} · ${_handName(strings, photo.hand)}';
    final tint = CupertinoTheme.of(context).primaryColor;
    return Semantics(
      button: true,
      selected: selecting ? selected : null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: CupertinoColors.systemGrey6.resolveFrom(context),
                      child: _PhotoImage(photo.file, thumbnail: true),
                    ),
                    if (selecting)
                      PositionedDirectional(
                        top: 8,
                        end: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                CupertinoColors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              selected
                                  ? CupertinoIcons.check_mark_circled_solid
                                  : CupertinoIcons.circle,
                              color: selected ? tint : CupertinoColors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: CupertinoTheme.of(context).textTheme.tabLabelTextStyle,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoImage extends StatelessWidget {
  const _PhotoImage(this.file, {this.thumbnail = false});
  final File file;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) => Image.file(
        file,
        fit: thumbnail ? BoxFit.cover : BoxFit.contain,
        cacheWidth: thumbnail ? 480 : null,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Text(AppLocalizations.of(context).photoUnavailable),
        ),
      );
}

class _PhotoDetails extends StatelessWidget {
  const _PhotoDetails({required this.photo});
  final _Photo photo;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(_formatDate(context, photo.date)),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AspectRatio(aspectRatio: 1, child: _PhotoImage(photo.file)),
            const SizedBox(height: 16),
            Text(strings.photoTagHand),
            Wrap(
              children: [
                for (final hand in _PhotoJournalScreenState._hands)
                  CupertinoButton(
                    onPressed: () => Navigator.pop(context, hand),
                    child: Text(_handName(strings, hand)),
                  ),
              ],
            ),
            CupertinoButton(
              onPressed: () => _changeDate(context),
              child: Text(strings.photoChangeDate),
            ),
            CupertinoButton(
              onPressed: () => Navigator.of(context).push<bool>(
                CupertinoPageRoute(
                  builder: (context) => _ExportScreen(
                    photos: [photo],
                    video: false,
                  ),
                ),
              ),
              child: Text(strings.photoExportSingle),
            ),
            CupertinoButton(
              onPressed: () => Navigator.pop(context, 'remove'),
              child: Text(
                strings.photoDelete,
                style: TextStyle(
                  color: CupertinoColors.systemRed.resolveFrom(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeDate(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final now = DateTime.now();
    var selection = DateTime(photo.date.year, photo.date.month, photo.date.day);
    if (selection.isAfter(now)) {
      selection = DateTime(now.year, now.month, now.day);
    }
    final date = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) => Container(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        height: 300,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              CupertinoButton(
                onPressed: () => Navigator.pop(context, selection),
                child: Text(strings.photoDone),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selection,
                  minimumDate: DateTime(1901),
                  maximumDate: now,
                  onDateTimeChanged: (value) => selection = value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (date != null && context.mounted) Navigator.pop(context, date);
  }
}

class _ComparisonScreen extends StatefulWidget {
  const _ComparisonScreen({
    required this.photos,
    this.onComparisonShared,
    this.onVideoShared,
  });

  final List<_Photo> photos;
  final VoidCallback? onComparisonShared;
  final VoidCallback? onVideoShared;

  @override
  State<_ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<_ComparisonScreen> {
  bool _slider = true;
  double _position = 0.5;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final photos = widget.photos;
    final first = photos.first;
    final last = photos.last;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(strings.photoCompare)),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CupertinoSlidingSegmentedControl<bool>(
              groupValue: _slider,
              children: {
                true: Text(strings.photoSlider),
                false: Text(strings.photoSideBySide),
              },
              onValueChanged: (value) =>
                  setState(() => _slider = value ?? true),
            ),
            const SizedBox(height: 16),
            if (_slider) ...[
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PhotoImage(last.file),
                    ClipRect(
                      clipper: _ComparisonClipper(_position),
                      child: ColoredBox(
                        color: CupertinoColors.systemBackground.resolveFrom(
                          context,
                        ),
                        child: _PhotoImage(first.file),
                      ),
                    ),
                    Align(
                      alignment: Alignment(_position * 2 - 1, 0),
                      child: Container(width: 2, color: CupertinoColors.white),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: strings.photoSlider,
                child: CupertinoSlider(
                  value: _position,
                  onChanged: (value) => setState(() => _position = value),
                ),
              ),
            ] else
              Row(
                children: [
                  for (final photo in [first, last])
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 0.85,
                        child: _PhotoImage(photo.file),
                      ),
                    ),
                ],
              ),
            Row(
              children: [
                Expanded(child: Text(_formatDate(context, first.date))),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatDate(context, last.date),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            CupertinoButton.filled(
              onPressed: () => _openExport(false),
              child: Text(strings.photoExportImage),
            ),
            CupertinoButton(
              onPressed: () => _openExport(true),
              child: Text(strings.photoExportVideo),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openExport(bool video) async {
    final shared = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(
        builder: (context) =>
            _ExportScreen(photos: widget.photos, video: video),
      ),
    );
    if (shared == true && mounted) {
      if (video) {
        widget.onVideoShared?.call();
      } else {
        widget.onComparisonShared?.call();
      }
    }
  }
}

class _ComparisonClipper extends CustomClipper<Rect> {
  const _ComparisonClipper(this.fraction);
  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_ComparisonClipper oldClipper) =>
      oldClipper.fraction != fraction;
}

class _ExportScreen extends StatefulWidget {
  const _ExportScreen({required this.photos, required this.video});
  final List<_Photo> photos;
  final bool video;

  @override
  State<_ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<_ExportScreen> {
  final _caption = TextEditingController();
  String _aspect = '9:16';
  int _seconds = 8;
  bool _branding = false;
  bool _dates = true;
  bool _crossfade = false;
  bool _busy = false;
  bool _error = false;
  String? _preview;

  @override
  void dispose() {
    _caption.dispose();
    final preview = _preview;
    if (preview != null) {
      _discard(preview);
    }
    super.dispose();
  }

  Future<void> _discard(String preview) async {
    try {
      await _photos.invokeMethod<void>('discardExport', {'file': preview});
    } on PlatformException {
      // The share sheet may already have removed this export.
    }
  }

  Future<void> _prepare() async {
    final previous = _preview;
    setState(() {
      _busy = true;
      _error = false;
      _preview = null;
    });
    final dates = _dates
        ? widget.photos
            .map((photo) => _formatDate(context, photo.date))
            .toList()
        : <String>[];
    final caption = _caption.text.trim();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    try {
      if (previous != null) await _discard(previous);
      final preview = await _photos.invokeMethod<String>('prepareExport', {
        'ids': widget.photos.map((photo) => photo.id).toList(),
        'aspect': _aspect,
        'video': widget.video,
        'seconds': _seconds,
        'caption': caption,
        'branding': _branding,
        'dates': dates,
        'crossfade': _crossfade && !reduceMotion,
      });
      if (preview == null) throw StateError('Missing export path');
      if (!mounted) {
        await _discard(preview);
        return;
      }
      setState(() => _preview = preview);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    final preview = _preview;
    if (preview == null) return;
    setState(() => _busy = true);
    try {
      final shared = await _photos.invokeMethod<bool>('shareExport', {
        'file': preview,
      });
      if (!mounted) return;
      setState(() => _preview = null);
      if (shared == true) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _play() async {
    try {
      await _photos.invokeMethod<void>('viewVideo', {'file': _preview});
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  Widget _toggle(String title, bool value, ValueChanged<bool> changed) {
    return CupertinoListTile(
      title: Text(title),
      trailing: CupertinoSwitch(
        value: value,
        onChanged: _busy ? null : (value) => setState(() => changed(value)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final preview = _preview;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          widget.video
              ? strings.photoExportVideo
              : widget.photos.length == 1
                  ? strings.photoExportSingle
                  : strings.photoExportImage,
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(strings.photoSharePrivacy),
            const SizedBox(height: 14),
            if (preview != null) ...[
              if (widget.video)
                CupertinoButton(
                  onPressed: _busy ? null : _play,
                  child: Text(strings.photoPlayPreview),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: _PhotoImage(File(preview)),
                ),
              CupertinoButton.filled(
                onPressed: _busy ? null : _share,
                child: Text(strings.photoShare),
              ),
              CupertinoButton(
                onPressed: _busy
                    ? null
                    : () {
                        setState(() => _preview = null);
                        _discard(preview);
                      },
                child: Text(strings.photoEditExport),
              ),
            ] else ...[
              if (widget.video)
                CupertinoSlidingSegmentedControl<int>(
                  groupValue: _seconds,
                  onValueChanged: (value) {
                    if (!_busy) setState(() => _seconds = value ?? 8);
                  },
                  children: {
                    for (final duration in [4, 8, 12, 20])
                      duration: Text(strings.photoSeconds(duration)),
                  },
                )
              else
                CupertinoSlidingSegmentedControl<String>(
                  groupValue: _aspect,
                  onValueChanged: (value) {
                    if (!_busy) setState(() => _aspect = value ?? '9:16');
                  },
                  children: {
                    for (final ratio in ['9:16', '1:1', '4:5'])
                      ratio: Text(ratio),
                  },
                ),
              CupertinoListSection.insetGrouped(
                children: [
                  _toggle(
                      strings.photoDates, _dates, (value) => _dates = value),
                  _toggle(
                    strings.photoBranding,
                    _branding,
                    (value) => _branding = value,
                  ),
                  if (widget.video && !reducedMotion)
                    _toggle(
                      strings.photoCrossfade,
                      _crossfade,
                      (value) => _crossfade = value,
                    ),
                ],
              ),
              CupertinoTextField(
                controller: _caption,
                enabled: !_busy,
                placeholder: strings.photoCaption,
                maxLength: 120,
                maxLines: 2,
              ),
              const SizedBox(height: 14),
              CupertinoButton.filled(
                onPressed: _busy ? null : _prepare,
                child: _busy
                    ? const CupertinoActivityIndicator()
                    : Text(strings.photoPreview),
              ),
            ],
            if (_error) ...[
              const SizedBox(height: 12),
              Text(strings.photoError),
            ],
          ],
        ),
      ),
    );
  }
}
