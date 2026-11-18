import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AlarmCapabilities {
  const AlarmCapabilities({
    required this.supportsAlarmKit,
    required this.iosVersion,
    required this.authorizationStatus,
  });

  factory AlarmCapabilities.fromMap(Map<Object?, Object?> map) {
    return AlarmCapabilities(
      supportsAlarmKit: (map['supportsAlarmKit'] as bool?) ?? false,
      iosVersion: (map['iosVersion'] as String?) ?? 'unknown',
      authorizationStatus:
          (map['authorizationStatus'] as String?) ?? 'notDetermined',
    );
  }

  final bool supportsAlarmKit;
  final String iosVersion;
  final String authorizationStatus;
}

class AlarmService {
  AlarmService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('com.app.alarmkit/methods');

  final MethodChannel _channel;

  Future<AlarmCapabilities> getCapabilities() async {
    final result =
        await _channel.invokeMapMethod<Object?, Object?>('getCapabilities');
    return AlarmCapabilities.fromMap(result ?? const {});
  }

  Future<bool> requestAuthorization() async {
    final granted = await _channel.invokeMethod<bool>('requestAuthorization');
    return granted ?? false;
  }

  Future<String> scheduleAlarm({
    required String id,
    required String title,
    required int hour,
    required int minute,
    List<int> weekdays = const [],
    int? snoozeDurationSeconds,
  }) async {
    final alarmId = await _channel.invokeMethod<String>('scheduleAlarm', {
      'id': id,
      'title': title,
      'hour': hour,
      'minute': minute,
      'weekdays': weekdays,
      'snoozeDurationSeconds': snoozeDurationSeconds,
    });
    return alarmId ?? id;
  }

  Future<void> cancelAlarm(String id) async {
    await _channel.invokeMethod<void>('cancelAlarm', {'id': id});
  }
}

final alarmServiceProvider = Provider<AlarmService>((ref) => AlarmService());
