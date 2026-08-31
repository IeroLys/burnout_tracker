import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/preset_activity.dart';
import '../models/activity_type.dart';

class PresetRepository extends ChangeNotifier {
  static const String _boxName = 'preset_activities';
  late Box<PresetActivity> _box;

  Future<void> init() async {
    _box = await Hive.openBox<PresetActivity>(_boxName);
    await _seedDefaultsIfNeeded();
  }

  Future<void> _seedDefaultsIfNeeded() async {
    if (_box.isEmpty) {
      final defaults = [
        PresetActivity(id: const Uuid().v4(), name: 'Сон', isDefault: true, typeIndex: ActivityType.booster.index, emoji: '😴'),
        PresetActivity(id: const Uuid().v4(), name: 'Прогулка', isDefault: true, typeIndex: ActivityType.booster.index, emoji: '🚶'),
        PresetActivity(id: const Uuid().v4(), name: 'Хобби', isDefault: true, typeIndex: ActivityType.booster.index, emoji: '🎨'),
        PresetActivity(id: const Uuid().v4(), name: 'Соцсети', isDefault: true, typeIndex: ActivityType.drainer.index, emoji: '📱'),
        PresetActivity(id: const Uuid().v4(), name: 'Неприятный разговор', isDefault: true, typeIndex: ActivityType.drainer.index, emoji: '💬'),
        PresetActivity(id: const Uuid().v4(), name: 'Быт', isDefault: true, typeIndex: ActivityType.drainer.index, emoji: '🧹'),
      ];
      for (final preset in defaults) {
        await _box.put(preset.id, preset);
      }
    }
  }

  List<PresetActivity> getAll() {
    return _box.values.toList()
      ..sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return a.name.compareTo(b.name);
      });
  }

  List<PresetActivity> getBoosters() => 
      getAll().where((p) => p.type == ActivityType.booster).toList();

  List<PresetActivity> getDrainers() => 
      getAll().where((p) => p.type == ActivityType.drainer).toList();

  Future<PresetActivity> create({
    required String name,
    required ActivityType type,
    String? emoji,
  }) async {
    final preset = PresetActivity(
      id: const Uuid().v4(),
      name: name,
      isDefault: false,
      typeIndex: type.index,
      emoji: emoji,
    );
    await _box.put(preset.id, preset);
    notifyListeners();
    return preset;
  }

  Future<void> delete(String id) async {
    final preset = _box.get(id);
    if (preset != null && !preset.isDefault) {
      await _box.delete(id);
      notifyListeners();
    }
  }

  // Для импорта
  Future<void> clearAll() async {
    await _box.clear();
    notifyListeners();
  }

  Future<void> importFromJson(Map<String, dynamic> json) async {
    final preset = PresetActivity(
      id: json['id'],
      name: json['name'],
      isDefault: json['isDefault'] ?? false,
      typeIndex: json['typeIndex'],
      emoji: json['emoji'],
    );
    await _box.put(preset.id, preset);
    notifyListeners();
  }

    Future<void> update(PresetActivity preset) async {
    await _box.put(preset.id, preset);
    notifyListeners();
  }
}