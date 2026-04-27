import 'package:bebek_takip/services/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BabyDateTimeNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('date');
    if (str != null) state = DateTime.parse(str);
  }

  Future<void> write(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('date', time.toIso8601String());
    state = time;
    await NotificationService.scheduleAll(time);
  }

  Future<void> delete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('date');
    state = null;
    await NotificationService.cancelAll();
  }
}

final babyDateTimeProvider =
    NotifierProvider<BabyDateTimeNotifier, DateTime?>(
  BabyDateTimeNotifier.new,
);
