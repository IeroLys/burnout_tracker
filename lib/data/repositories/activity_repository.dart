import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/activity_instance.dart';
import '../models/activity_type.dart';

class ActivityRepository extends ChangeNotifier {
  static const String _boxName = 'activity_instances';
  late Box<ActivityInstance> _box;

  Future<void> init() async {
    _box = await Hive.openBox<ActivityInstance>(_boxName);
  }

  Future<ActivityInstance> create({
    required String name,
    required ActivityType type,
    required int weight,
    String? presetId,
    DateTime? timestamp,
  }) async {
    final instance = ActivityInstance(
      id: const Uuid().v4(),
      timestamp: timestamp ?? DateTime.now(),
      name: name,
      typeIndex: type.index,
      weight: weight,
      presetId: presetId,
    );
    await _box.put(instance.id, instance);
    notifyListeners();
    return instance;
  }

  List<ActivityInstance> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<ActivityInstance> getForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return getAll().where((a) => 
      a.timestamp.isAfter(start.subtract(const Duration(seconds: 1))) && 
      a.timestamp.isBefore(end)
    ).toList();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

    Future<void> clearAll() async {
    await _box.clear();
    notifyListeners();
  }

  Future<void> importFromJson(Map<String, dynamic> json) async {
    final instance = ActivityInstance(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      name: json['name'],
      typeIndex: json['typeIndex'],
      weight: json['weight'],
      presetId: json['presetId'],
    );
    await _box.put(instance.id, instance);
    notifyListeners();
  }

    Future<void> update(ActivityInstance instance) async {
    await _box.put(instance.id, instance);
    notifyListeners();
  }
}