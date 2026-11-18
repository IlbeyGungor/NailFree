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
  AlarmService({
    MethodChannel? channel,
    EventChannel? eventChannel,
  })  : _channel = channel ?? const MethodChannel('com.app.alarmkit/methods'),
        _eventChannel =
            eventChannel ?? const EventChannel('com.app.alarmkit/events');

  final MethodChannel _channel;
  final EventChannel _eventChannel;

  Stream<Map<String, dynamic>> get events {
    return _eventChannel.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return event.map((k, v) => MapEntry(k.toString(), v));
      }
      return <String, dynamic>{'raw': event};
    });
  }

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
    String? soundName,
  }) async {
    final alarmId = await _channel.invokeMethod<String>('scheduleAlarm', {
      'id': id,
      'title': title,
      'hour': hour,
      'minute': minute,
      'weekdays': weekdays,
      'snoozeDurationSeconds': snoozeDurationSeconds,
      'soundName': soundName,
    });
    return alarmId ?? id;
  }

  Future<String> scheduleCountdown({
    required String id,
    required String title,
    required int durationSeconds,
  }) async {
    final alarmId = await _channel.invokeMethod<String>('scheduleCountdown', {
      'id': id,
      'title': title,
      'durationSeconds': durationSeconds,
    });
    return alarmId ?? id;
  }

  Future<void> cancelAlarm(String id) async {
    await _channel.invokeMethod<void>('cancelAlarm', {'id': id});
  }

  Future<void> cancelAllAlarms() async {
    await _channel.invokeMethod<void>('cancelAllAlarms');
  }

  Future<List<Map<String, dynamic>>> getScheduledAlarms() async {
    final result = await _channel
        .invokeListMethod<Map<Object?, Object?>>('getScheduledAlarms');
    return (result ?? const [])
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }
}

final alarmServiceProvider = Provider<AlarmService>((ref) => AlarmService());

final alarmCapabilitiesProvider = FutureProvider<AlarmCapabilities>((ref) {
  return ref.watch(alarmServiceProvider).getCapabilities();
});
