// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preset_activity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PresetActivityAdapter extends TypeAdapter<PresetActivity> {
  @override
  final int typeId = 2;

  @override
  PresetActivity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PresetActivity(
      id: fields[0] as String,
      name: fields[1] as String,
      isDefault: fields[2] as bool,
      typeIndex: fields[3] as int,
      emoji: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PresetActivity obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.isDefault)
      ..writeByte(3)
      ..write(obj.typeIndex)
      ..writeByte(4)
      ..write(obj.emoji);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PresetActivityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
