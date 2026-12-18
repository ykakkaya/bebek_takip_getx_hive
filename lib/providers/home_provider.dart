import 'package:flutter_riverpod/flutter_riverpod.dart';

class CurrentIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void changeTo(int index) => state = index;
}

final currentIndexProvider = NotifierProvider<CurrentIndexNotifier, int>(
  CurrentIndexNotifier.new,
);
