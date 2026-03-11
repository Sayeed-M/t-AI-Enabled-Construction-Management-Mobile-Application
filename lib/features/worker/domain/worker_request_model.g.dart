// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_request_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkerRequestModelAdapter extends TypeAdapter<WorkerRequestModel> {
  @override
  final int typeId = 12;

  @override
  WorkerRequestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkerRequestModel(
      id: fields[0] as String,
      workerId: fields[1] as String,
      workerName: fields[2] as String,
      type: fields[3] as String,
      description: fields[4] as String,
      status: fields[5] as String,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WorkerRequestModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workerId)
      ..writeByte(2)
      ..write(obj.workerName)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkerRequestModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
