// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tool_request_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ToolRequestModelAdapter extends TypeAdapter<ToolRequestModel> {
  @override
  final int typeId = 10;

  @override
  ToolRequestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ToolRequestModel(
      id: fields[0] as String,
      toolName: fields[1] as String,
      workerId: fields[2] as String,
      workerName: fields[3] as String,
      reason: fields[4] as String,
      status: fields[5] as String,
      requestedAt: fields[6] as DateTime,
      toolId: fields[8] as String?,
      returnDate: fields[7] as DateTime?,
      projectId: fields[9] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, ToolRequestModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.toolName)
      ..writeByte(2)
      ..write(obj.workerId)
      ..writeByte(3)
      ..write(obj.workerName)
      ..writeByte(4)
      ..write(obj.reason)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.requestedAt)
      ..writeByte(7)
      ..write(obj.returnDate)
      ..writeByte(8)
      ..write(obj.toolId)
      ..writeByte(9)
      ..write(obj.projectId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ToolRequestModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
