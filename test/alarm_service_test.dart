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
}
