import 'package:hive/hive.dart';

part 'app_notification.g.dart';

@HiveType(typeId: 3)
class AppNotification extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String time; // "09:00"

  @HiveField(2)
  String message;

  @HiveField(3)
  bool enabled;

  AppNotification({
    required this.id,
    required this.time,
    required this.message,
    required this.enabled,
  });
}