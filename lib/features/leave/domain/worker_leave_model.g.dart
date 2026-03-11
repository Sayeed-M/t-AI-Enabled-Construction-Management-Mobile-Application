// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_leave_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkerLeaveModelAdapter extends TypeAdapter<WorkerLeaveModel> {
  @override
  final int typeId = 13;

  @override
  WorkerLeaveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkerLeaveModel(
      id: fields[0] as String,
      workerId: fields[1] as int,
      leaveType: fields[2] as String,
      fromDate: fields[3] as DateTime,
      toDate: fields[4] as DateTime,
      reason: fields[5] as String,
      status: fields[6] as String,
      rejectionReason: fields[7] as String?,
      documentUrl: fields[8] as String?,
      appliedAt: fields[9] as DateTime,
      workerName: fields[10] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WorkerLeaveModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workerId)
      ..writeByte(2)
      ..write(obj.leaveType)
      ..writeByte(3)
      ..write(obj.fromDate)
      ..writeByte(4)
      ..write(obj.toDate)
      ..writeByte(5)
      ..write(obj.reason)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.rejectionReason)
      ..writeByte(8)
      ..write(obj.documentUrl)
      ..writeByte(9)
      ..write(obj.appliedAt)
      ..writeByte(10)
      ..write(obj.workerName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkerLeaveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
