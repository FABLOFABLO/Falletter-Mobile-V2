import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final lastSeenNotificationProvider =
    StateNotifierProvider<LastSeenNotificationNotifier, DateTime?>(
      (ref) => LastSeenNotificationNotifier()..load(),
    );

class LastSeenNotificationNotifier extends StateNotifier<DateTime?> {
  LastSeenNotificationNotifier() : super(null);

  static const _key = 'lastSeenNotificationAt';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value != null) {
      state = DateTime.tryParse(value);
    }
  }

  Future<void> markAllSeen() async {
    final now = DateTime.now();
    state = now;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, now.toIso8601String());
  }
}
