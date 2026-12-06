import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local aggregate counters only. No questionnaire values or identifiers.
class LocalEvents {
  LocalEvents(this.preferences);

  final SharedPreferences preferences;
  static const key = 'nailfree.events.v1';

  Future<void> record(String event) async {
    final stored = preferences.getString(key);
    final counts = stored == null
        ? <String, dynamic>{}
        : jsonDecode(stored) as Map<String, dynamic>;
    final previous = (counts[event] as int?) ?? 0;
    if (event.startsWith('first_') && previous > 0) return;
    counts[event] = previous + 1;
    await preferences.setString(key, jsonEncode(counts));
  }
}
