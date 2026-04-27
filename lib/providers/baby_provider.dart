import 'package:bebek_takip/data/hive_local_storage.dart';
import 'package:bebek_takip/data/local_storage.dart';
import 'package:bebek_takip/models/baby_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BabyNotifier extends Notifier<List<Baby>> {
  final LocalStorage _storage = HiveLocalStorage();

  @override
  List<Baby> build() {
    _loadAll();
    return [];
  }

  Future<void> _loadAll() async {
    state = await _storage.getAllBaby();
  }

  Future<void> addBaby(Baby baby) async {
    await _storage.addBaby(baby: baby);
    await _loadAll();
  }

  Future<void> removeBaby(Baby baby) async {
    await _storage.deleteBaby(baby: baby);
    await _loadAll();
  }

  Future<void> updateBaby(
    Baby baby,
    String weight,
    String height,
    String head,
    String? note,
    DateTime? time,
  ) async {
    baby.weight = double.tryParse(weight) ?? baby.weight;
    baby.height = double.tryParse(height) ?? baby.height;
    baby.head = double.tryParse(head) ?? baby.head;
    baby.note = note;
    baby.time = time ?? baby.time;
    await _storage.updateBaby(baby: baby);
    await _loadAll();
  }
}

final babyProvider = NotifierProvider<BabyNotifier, List<Baby>>(
  BabyNotifier.new,
);
