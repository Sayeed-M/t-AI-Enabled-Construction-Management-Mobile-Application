// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_insight_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AIInsightModelAdapter extends TypeAdapter<AIInsightModel> {
  @override
  final int typeId = 32;

  @override
  AIInsightModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AIInsightModel(
      id: fields[0] as String,
      projectId: fields[1] as int,
      type: fields[2] as String,
      message: fields[3] as String,
      severity: fields[4] as String,
      date: fields[6] as DateTime,
      predictedValue: fields[5] as String?,
      recommendedAction: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AIInsightModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.projectId)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.message)
      ..writeByte(4)
      ..write(obj.severity)
      ..writeByte(5)
      ..write(obj.predictedValue)
      ..writeByte(6)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.recommendedAction);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AIInsightModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
