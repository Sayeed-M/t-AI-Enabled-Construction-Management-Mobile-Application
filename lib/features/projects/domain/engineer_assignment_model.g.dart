// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'engineer_assignment_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EngineerAssignmentModelAdapter
    extends TypeAdapter<EngineerAssignmentModel> {
  @override
  final int typeId = 20;

  @override
  EngineerAssignmentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EngineerAssignmentModel(
      engineerId: fields[0] as int,
      projectId: fields[1] as int,
      role: fields[2] as String,
      allocatedBudget: fields[3] as double,
    );
  }

  @override
  void write(BinaryWriter writer, EngineerAssignmentModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.engineerId)
      ..writeByte(1)
      ..write(obj.projectId)
      ..writeByte(2)
      ..write(obj.role)
      ..writeByte(3)
      ..write(obj.allocatedBudget);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EngineerAssignmentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
