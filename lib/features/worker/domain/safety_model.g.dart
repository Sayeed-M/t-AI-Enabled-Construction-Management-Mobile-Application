// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'safety_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SafetyModelAdapter extends TypeAdapter<SafetyModel> {
  @override
  final int typeId = 9;

  @override
  SafetyModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SafetyModel(
      id: fields[0] as String,
      workerId: fields[1] as int,
      projectId: fields[2] as String,
      checklistItems: (fields[3] as Map).cast<String, bool>(),
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SafetyModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workerId)
      ..writeByte(2)
      ..write(obj.projectId)
      ..writeByte(3)
      ..write(obj.checklistItems)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SafetyModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
