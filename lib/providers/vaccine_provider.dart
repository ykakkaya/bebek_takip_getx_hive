import 'package:bebek_takip/providers/baby_datetime_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final vaccineScheduleProvider = Provider<List<Map<String, String>>>((ref) {
  final birthDate = ref.watch(babyDateTimeProvider) ?? DateTime(2021);
  String fmt(DateTime d) =>
      "${d.day.toString()}/${d.month.toString()}/${d.year.toString()}";

  return [
    {'age': "Doğunca :${fmt(birthDate)}", 'vaccine': 'Hepatit B (1. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 30))), 'vaccine': 'Hepatit B (2. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 60))), 'vaccine': 'BCG, DaBT-İPA-Hib (1. doz), KPA (1. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 120))), 'vaccine': 'DaBT-İPA-Hib (2. doz), KPA (2. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 180))), 'vaccine': 'Hepatit B (3. doz), DaBT-İPA-Hib (3. doz), KPA (3. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 365))), 'vaccine': 'KPA (4. doz), KKK (1. doz), Suçiçeği (1. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 540))), 'vaccine': 'DaBT-İPA-Hib (4. doz), KKK (2. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 730))), 'vaccine': 'Hepatit A (1. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 900))), 'vaccine': 'Hepatit A (2. doz)'},
    {'age': fmt(birthDate.add(const Duration(days: 1440))), 'vaccine': 'DaBT-İPA (5. doz)'},
    {'age': '', 'vaccine': ''},
  ];
});

class CheckedListNotifier extends Notifier<List<bool>> {
  @override
  List<bool> build() => List.filled(11, false);

  void toggle(int index) {
    final newList = List<bool>.from(state);
    newList[index] = !newList[index];
    state = newList;
  }
}

final checkedListProvider = NotifierProvider<CheckedListNotifier, List<bool>>(
  CheckedListNotifier.new,
);
