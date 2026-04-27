import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GenderNotifier extends Notifier<bool> {
  // true = erkek, false = kız
  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('isBoy') ?? true;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isBoy', state);
  }
}

final genderProvider = NotifierProvider<GenderNotifier, bool>(
  GenderNotifier.new,
);
