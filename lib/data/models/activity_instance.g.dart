// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_instance.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ActivityInstanceAdapter extends TypeAdapter<ActivityInstance> {
  @override
  final int typeId = 1;

  @override
  ActivityInstance read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ActivityInstance(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      name: fields[2] as String,
      typeIndex: fields[3] as int,
      weight: fields[4] as int,
      presetId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ActivityInstance obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.typeIndex)
      ..writeByte(4)
      ..write(obj.weight)
      ..writeByte(5)
      ..write(obj.presetId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityInstanceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
