// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'demo_story_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DemoStoryModelAdapter extends TypeAdapter<DemoStoryModel> {
  @override
  final int typeId = 200;

  @override
  DemoStoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DemoStoryModel(
      id: fields[0] as String,
      title: fields[1] as String,
      projectName: fields[2] as String,
      actors: (fields[3] as List).cast<String>(),
      roles: (fields[4] as List).cast<String>(),
      projectBudget: fields[5] as String,
      dailyCosts: fields[6] as String,
      storyBody: fields[7] as String,
      costTable: (fields[8] as Map?)?.cast<String, String>(),
      clientRemarks: fields[9] as String?,
      engineerNotes: fields[10] as String?,
      aiPredictions: fields[11] as String?,
      tags: (fields[12] as List).cast<String>(),
      createdAt: fields[13] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DemoStoryModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.projectName)
      ..writeByte(3)
      ..write(obj.actors)
      ..writeByte(4)
      ..write(obj.roles)
      ..writeByte(5)
      ..write(obj.projectBudget)
      ..writeByte(6)
      ..write(obj.dailyCosts)
      ..writeByte(7)
      ..write(obj.storyBody)
      ..writeByte(8)
      ..write(obj.costTable)
      ..writeByte(9)
      ..write(obj.clientRemarks)
      ..writeByte(10)
      ..write(obj.engineerNotes)
      ..writeByte(11)
      ..write(obj.aiPredictions)
      ..writeByte(12)
      ..write(obj.tags)
      ..writeByte(13)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DemoStoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
