// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tool_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ToolModelAdapter extends TypeAdapter<ToolModel> {
  @override
  final int typeId = 11;

  @override
  ToolModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ToolModel(
      id: fields[0] as String,
      name: fields[1] as String,
      totalQuantity: fields[2] as int,
      availableQuantity: fields[3] as int,
      description: fields[4] as String,
      condition: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ToolModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.totalQuantity)
      ..writeByte(3)
      ..write(obj.availableQuantity)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.condition);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ToolModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
