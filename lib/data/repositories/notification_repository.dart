import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/app_notification.dart';

class NotificationRepository extends ChangeNotifier {
  static const String _boxName = 'app_notifications';
  late Box<AppNotification> _box;

  Future<void> init() async {
    _box = await Hive.openBox<AppNotification>(_boxName);
  }

  List<AppNotification> getAll() {
    return _box.values.toList()
      ..sort((a, b) => a.time.compareTo(b.time));
  }

  Future<AppNotification> create({
    required String time,
    required String message,
    bool enabled = true,
  }) async {
    final notification = AppNotification(
      id: const Uuid().v4(),
      time: time,
      message: message,
      enabled: enabled,
    );
    await _box.put(notification.id, notification);
    notifyListeners();
    return notification;
  }

  Future<void> toggle(String id) async {
    final n = _box.get(id);
    if (n != null) {
      n.enabled = !n.enabled;
      await n.save();
      notifyListeners();
    }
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
    final notification = AppNotification(
      id: json['id'],
      time: json['time'],
      message: json['message'],
      enabled: json['enabled'],
    );
    await _box.put(notification.id, notification);
    notifyListeners();
  }

    Future<void> update(AppNotification notification) async {
    await _box.put(notification.id, notification);
    notifyListeners();
  }

}