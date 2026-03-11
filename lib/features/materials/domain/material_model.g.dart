// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MaterialRequestModelAdapter extends TypeAdapter<MaterialRequestModel> {
  @override
  final int typeId = 5;

  @override
  MaterialRequestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MaterialRequestModel(
      id: fields[0] as int,
      itemName: fields[1] as String,
      quantity: fields[2] as int,
      unit: fields[3] as String,
      status: fields[4] as String,
      projectId: fields[5] as int,
      requesterId: fields[6] as int,
      createdAt: fields[7] as DateTime,
      requiredDate: fields[8] as DateTime,
      priority: fields[9] as String,
      description: fields[10] as String,
      decisionDate: fields[11] as DateTime?,
      decidedBy: fields[12] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, MaterialRequestModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.itemName)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.unit)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.projectId)
      ..writeByte(6)
      ..write(obj.requesterId)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.requiredDate)
      ..writeByte(9)
      ..write(obj.priority)
      ..writeByte(10)
      ..write(obj.description)
      ..writeByte(11)
      ..write(obj.decisionDate)
      ..writeByte(12)
      ..write(obj.decidedBy);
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
