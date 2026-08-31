import 'package:hive/hive.dart';
import 'activity_type.dart';

part 'activity_instance.g.dart';

@HiveType(typeId: 1)
class ActivityInstance extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String name;

  @HiveField(3)
  int typeIndex; // ActivityType index

  @HiveField(4)
  int weight; // 1-5

  @HiveField(5)
  String? presetId; // nullable, ссылка на PresetActivity

  ActivityInstance({
    required this.id,
    required this.timestamp,
    required this.name,
    required this.typeIndex,
    required this.weight,
    this.presetId,
  });

  ActivityType get type => ActivityType.values[typeIndex];
  set type(ActivityType value) => typeIndex = value.index;
}