// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 2;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as int,
      title: fields[1] as String,
      description: fields[2] as String,
      status: fields[3] as String,
      projectId: fields[4] as int,
      createdAt: fields[5] as DateTime,
      updatedAt: fields[6] as DateTime,
      assigneeId: fields[7] as int?,
      deadline: fields[8] as DateTime?,
      materialsRequired: (fields[9] as List).cast<String>(),
      toolsRequired: (fields[10] as List).cast<String>(),
      assignedWorkerIds: (fields[11] as List).cast<String>(),
      progressPhotos: (fields[12] as List).cast<String>(),
      workerNotes: fields[13] as String?,
      pointsReward: fields[14] as int,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.projectId)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.assigneeId)
      ..writeByte(8)
      ..write(obj.deadline)
      ..writeByte(9)
      ..write(obj.materialsRequired)
      ..writeByte(10)
      ..write(obj.toolsRequired)
      ..writeByte(11)
      ..write(obj.assignedWorkerIds)
      ..writeByte(12)
      ..write(obj.progressPhotos)
      ..writeByte(13)
      ..write(obj.workerNotes)
      ..writeByte(14)
      ..write(obj.pointsReward);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
