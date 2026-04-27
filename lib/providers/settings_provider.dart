import 'package:bebek_takip/providers/baby_datetime_provider.dart';
import 'package:bebek_takip/services/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return true; // Default to true
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('notifications_enabled') ?? true;
  }

  Future<void> setNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    state = value;

    if (value) {
      // Re-schedule all notifications if enabled
      final birthDate = ref.read(babyDateTimeProvider);
      if (birthDate != null) {
        await NotificationService.scheduleAll(birthDate);
      }
    } else {
      // Cancel all if disabled
      await NotificationService.cancelAll();
    }
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, bool>(
  SettingsNotifier.new,
);
