// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_wage_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkerWageModelAdapter extends TypeAdapter<WorkerWageModel> {
  @override
  final int typeId = 14;

  @override
  WorkerWageModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkerWageModel(
      workerId: fields[0] as int,
      wageType: fields[1] as String,
      baseRate: fields[2] as double,
      overtimeRate: fields[3] as double,
      currency: fields[4] as String,
      updatedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WorkerWageModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.workerId)
      ..writeByte(1)
      ..write(obj.wageType)
      ..writeByte(2)
      ..write(obj.baseRate)
      ..writeByte(3)
      ..write(obj.overtimeRate)
      ..writeByte(4)
      ..write(obj.currency)
      ..writeByte(5)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkerWageModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
