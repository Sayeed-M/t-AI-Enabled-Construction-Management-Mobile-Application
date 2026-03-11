// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'points_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PointsModelAdapter extends TypeAdapter<PointsModel> {
  @override
  final int typeId = 22;

  @override
  PointsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PointsModel(
      id: fields[0] as String,
      workerId: fields[1] as String,
      points: fields[2] as int,
      reason: fields[3] as String,
      timestamp: fields[4] as DateTime,
      relatedTaskId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PointsModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.workerId)
      ..writeByte(2)
      ..write(obj.points)
      ..writeByte(3)
      ..write(obj.reason)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.relatedTaskId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PointsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
