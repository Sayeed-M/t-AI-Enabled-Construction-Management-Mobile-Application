// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_request_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MaterialRequestModelAdapter extends TypeAdapter<MaterialRequestModel> {
  @override
  final int typeId = 8;

  @override
  MaterialRequestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MaterialRequestModel(
      id: fields[0] as String,
      itemName: fields[1] as String,
      quantity: fields[2] as double,
      cost: fields[3] as double,
      requestedBy: fields[4] as String,
      projectId: fields[5] as int,
      reason: fields[6] as String,
      status: fields[7] as String,
      requestedAt: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MaterialRequestModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.itemName)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.cost)
      ..writeByte(4)
      ..write(obj.requestedBy)
      ..writeByte(5)
      ..write(obj.projectId)
      ..writeByte(6)
      ..write(obj.reason)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.requestedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaterialRequestModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
