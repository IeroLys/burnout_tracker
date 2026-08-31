import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/check_in.dart';
import '../models/checkin_type.dart';

class CheckInRepository extends ChangeNotifier {
  static const String _boxName = 'check_ins';
  late Box<CheckIn> _box;

  Future<void> init() async {
    _box = await Hive.openBox<CheckIn>(_boxName);
  }

  Future<CheckIn> create({
    required CheckInType type,
    required int energy,
    required int mood,
    int? sleep,
  }) async {
    final checkIn = CheckIn(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      typeIndex: type.index,
      energy: energy,
      mood: mood,
      sleep: sleep,
    );
    await _box.put(checkIn.id, checkIn);
    notifyListeners();
    return checkIn;
  }

  List<CheckIn> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  CheckIn? getLast() {
    final all = getAll();
    return all.isEmpty ? null : all.first;
  }

  List<CheckIn> getForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return getAll().where((c) => 
      c.timestamp.isAfter(start.subtract(const Duration(seconds: 1))) && 
      c.timestamp.isBefore(end)
    ).toList();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> update(CheckIn checkIn) async {
    await _box.put(checkIn.id, checkIn);
    notifyListeners();
  }

    Future<void> clearAll() async {
    await _box.clear();
    notifyListeners();
  }

  Future<void> importFromJson(Map<String, dynamic> json) async {
    final checkIn = CheckIn(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      typeIndex: json['typeIndex'],
      energy: json['energy'],
      mood: json['mood'],
      sleep: json['sleep'],
    );
    await _box.put(checkIn.id, checkIn);
    notifyListeners();
  }

}