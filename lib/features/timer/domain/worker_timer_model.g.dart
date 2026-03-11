// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_timer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkerTimerModelAdapter extends TypeAdapter<WorkerTimerModel> {
  @override
  final int typeId = 18;

  @override
  WorkerTimerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkerTimerModel(
      id: fields[0] as String,
      workerId: fields[1] as int,
      projectId: fields[2] as int,
      startTime: fields[3] as DateTime,
      endTime: fields[4] as DateTime?,
      durationSeconds: fields[5] as int,
      isRunning: fields[6] as bool,
      lastUpdated: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WorkerTimerModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workerId)
      ..writeByte(2)
      ..write(obj.projectId)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.durationSeconds)
      ..writeByte(6)
      ..write(obj.isRunning)
      ..writeByte(7)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkerTimerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
