// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkerModelAdapter extends TypeAdapter<WorkerModel> {
  @override
  final int typeId = 21;

  @override
  WorkerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkerModel(
      id: fields[0] as String,
      name: fields[1] as String,
      skillType: fields[2] as String,
      dailySalary: fields[3] as double,
      documents: (fields[4] as List).cast<String>(),
      assignedProjectId: fields[5] as int?,
      points: fields[6] as int,
      phone: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WorkerModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.skillType)
      ..writeByte(3)
      ..write(obj.dailySalary)
      ..writeByte(4)
      ..write(obj.documents)
      ..writeByte(5)
      ..write(obj.assignedProjectId)
      ..writeByte(6)
      ..write(obj.points)
      ..writeByte(7)
      ..write(obj.phone);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
