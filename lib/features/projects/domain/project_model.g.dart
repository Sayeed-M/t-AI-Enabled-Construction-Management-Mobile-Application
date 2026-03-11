// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProjectModelAdapter extends TypeAdapter<ProjectModel> {
  @override
  final int typeId = 1;

  @override
  ProjectModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectModel(
      id: fields[0] as int,
      title: fields[1] as String,
      description: fields[2] as String,
      progress: fields[3] as double,
      taskIds: (fields[4] as List).cast<int>(),
      createdAt: fields[5] as DateTime,
      updatedAt: fields[6] as DateTime,
      startDate: fields[7] as DateTime?,
      endDate: fields[8] as DateTime?,
      status: fields[9] as String,
      location: fields[10] as String,
      clientId: fields[11] as int?,
      milestones: (fields[12] as List).cast<MilestoneModel>(),
      documents: (fields[13] as List).cast<String>(),
      assignedEngineerIds: (fields[14] as List).cast<int>(),
      budget: fields[15] as double,
      budgetUsed: fields[16] as double,
      latitude: fields[17] as double,
      longitude: fields[18] as double,
      estimatedCompletion: fields[19] as DateTime?,
      materialsUsed: (fields[20] as List).cast<String>(),
      photos: (fields[21] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ProjectModel obj) {
    writer
      ..writeByte(22)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.progress)
      ..writeByte(4)
      ..write(obj.taskIds)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.startDate)
      ..writeByte(8)
      ..write(obj.endDate)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.location)
      ..writeByte(11)
      ..write(obj.clientId)
      ..writeByte(12)
      ..write(obj.milestones)
      ..writeByte(13)
      ..write(obj.documents)
      ..writeByte(14)
      ..write(obj.assignedEngineerIds)
      ..writeByte(15)
      ..write(obj.budget)
      ..writeByte(16)
      ..write(obj.budgetUsed)
      ..writeByte(17)
      ..write(obj.latitude)
      ..writeByte(18)
      ..write(obj.longitude)
      ..writeByte(19)
      ..write(obj.estimatedCompletion)
      ..writeByte(20)
      ..write(obj.materialsUsed)
      ..writeByte(21)
      ..write(obj.photos);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
