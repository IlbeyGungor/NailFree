import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/core/alarm/alarm_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.app.alarmkit/methods');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getCapabilities parses iOS 26 AlarmKit support', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getCapabilities') {
        return {
          'supportsAlarmKit': true,
          'iosVersion': '26.0',
          'authorizationStatus': 'authorized',
        };
      }
      return null;
    });

    final service = AlarmService(channel: channel);
    final caps = await service.getCapabilities();

    expect(caps.supportsAlarmKit, isTrue);
    expect(caps.iosVersion, '26.0');
    expect(caps.authorizationStatus, 'authorized');
  });

  test('getCapabilities parses iOS 17 fallback mode', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getCapabilities') {
        return {
          'supportsAlarmKit': false,
          'iosVersion': '18.2',
          'authorizationStatus': 'notDetermined',
        };
      }
      return null;
    });

    final service = AlarmService(channel: channel);
    final caps = await service.getCapabilities();

    expect(caps.supportsAlarmKit, isFalse);
    expect(caps.iosVersion, '18.2');
  });

  test(
      'scheduleAlarm, scheduleCountdown, getScheduledAlarms, and cancelAllAlarms forward expected arguments',
      () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'scheduleAlarm' ||
          call.method == 'scheduleCountdown') {
        return (call.arguments as Map)['id'];
      }
      if (call.method == 'getScheduledAlarms') {
        return [
          {'id': 'a1', 'identifier': 'a1', 'title': 'Wake Up'},
        ];
      }
      return null;
    });

    final service = AlarmService(channel: channel);
    final alarmId = await service.scheduleAlarm(
      id: 'a1',
      title: 'Wake Up',
      hour: 7,
      minute: 30,
      weekdays: const [2, 4, 6],
    );
    expect(alarmId, 'a1');

    final countdownId = await service.scheduleCountdown(
      id: 'c1',
      title: 'Focus',
      durationSeconds: 300,
    );
    expect(countdownId, 'c1');

    final scheduled = await service.getScheduledAlarms();
    expect(scheduled, hasLength(1));
    expect(scheduled.first['title'], 'Wake Up');

    await service.cancelAllAlarms();
    expect(calls.map((c) => c.method), [
      'scheduleAlarm',
      'scheduleCountdown',
      'getScheduledAlarms',
      'cancelAllAlarms',
    ]);
  });
}
