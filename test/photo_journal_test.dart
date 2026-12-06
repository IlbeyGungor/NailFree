import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ios_starter/features/photos/photo_journal.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.nailfree/photos');
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  final calls = <MethodCall>[];
  late Directory directory;
  late String imagePath;
  late List<Map<String, Object>> entries;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('nailfree-photo-test-');
    imagePath = '${directory.path}/photo.png';
    File(imagePath).writeAsBytesSync(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGM42VP9HwAGwgLQ'
        '7kZZzwAAAABJRU5ErkJggg==',
      ),
    );
    entries = [
      {
        'id': 'recent',
        'date': 1741478400,
        'hand': 'left',
        'file': imagePath,
      },
      {
        'id': 'baseline',
        'date': 1740873600,
        'hand': 'left',
        'file': imagePath,
      },
    ];
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'list':
          return entries;
        case 'remove':
          entries.removeWhere(
            (entry) => entry['id'] == call.arguments['id'],
          );
        case 'deleteAll':
          entries.clear();
        case 'prepareExport':
          return imagePath;
        case 'shareExport':
          return true;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    directory.deleteSync(recursive: true);
  });

  Widget app({VoidCallback? onComparisonShared}) => CupertinoApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PhotoJournalScreen(onComparisonShared: onComparisonShared),
      );

  testWidgets('camera is only opened after choosing it', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(calls.map((call) => call.method), ['list']);
    await tester.tap(find.text('Add a progress photo'));
    await tester.pumpAndSettle();
    expect(calls.map((call) => call.method), ['list']);
    await tester.tap(find.text('Use camera'));
    await tester.pumpAndSettle();
    final call = calls.singleWhere((call) => call.method == 'import');
    expect(call.arguments, {'camera': true, 'hand': 'unspecified'});
  }, variant: ios);

  testWidgets('photo removal requires confirmation', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recent')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete photo'));
    await tester.pumpAndSettle();
    expect(calls.where((call) => call.method == 'remove'), isEmpty);
    await tester.tap(
      find.widgetWithText(CupertinoDialogAction, 'Delete photo'),
    );
    await tester.pumpAndSettle();
    expect(entries.map((entry) => entry['id']), ['baseline']);
  }, variant: ios);

  testWidgets('preview precedes sharing and uses chronological photo IDs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var shared = false;
    await tester.pumpWidget(app(onComparisonShared: () => shared = true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compare (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create photo collage'));
    await tester.pumpAndSettle();
    expect(find.text('Share export'), findsNothing);
    await tester.tap(find.text('Generate preview'));
    await tester.pumpAndSettle();
    final prepare = calls.singleWhere((call) => call.method == 'prepareExport');
    expect(prepare.arguments['ids'], ['baseline', 'recent']);
    expect(prepare.arguments['branding'], false);
    expect(calls.where((call) => call.method == 'shareExport'), isEmpty);
    await tester.tap(find.text('Share export'));
    await tester.pumpAndSettle();
    expect(shared, true);
  }, variant: ios);
}
