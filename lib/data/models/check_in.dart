import 'package:hive/hive.dart';
import 'checkin_type.dart';

part 'check_in.g.dart';

@HiveType(typeId: 0)
class CheckIn extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  int typeIndex; // CheckInType index

  @HiveField(3)
  int energy; // 1-5

  @HiveField(4)
  int mood; // 1-5

  @HiveField(5)
  int? sleep; // 1-5, only for morning

  CheckIn({
    required this.id,
    required this.timestamp,
    required this.typeIndex,
    required this.energy,
    required this.mood,
    this.sleep,
  });

  CheckInType get type => CheckInType.values[typeIndex];

  set type(CheckInType value) => typeIndex = value.index;
}