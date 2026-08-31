import 'package:hive/hive.dart';
import 'activity_type.dart';

part 'preset_activity.g.dart';

@HiveType(typeId: 2)
class PresetActivity extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  bool isDefault;

  @HiveField(3)
  int typeIndex;

  @HiveField(4)
  String? emoji; // ✅ Новое поле для кастомного эмодзи

  PresetActivity({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.typeIndex,
    this.emoji,
  });

  ActivityType get type => ActivityType.values[typeIndex];
  set type(ActivityType value) => typeIndex = value.index;
}