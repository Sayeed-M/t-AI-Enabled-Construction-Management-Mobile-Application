// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_inventory_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MaterialInventoryModelAdapter
    extends TypeAdapter<MaterialInventoryModel> {
  @override
  final int typeId = 19;

  @override
  MaterialInventoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MaterialInventoryModel(
      id: fields[0] as String,
      name: fields[1] as String,
      category: fields[2] as String,
      currentStock: fields[3] as double,
      unit: fields[4] as String,
      reorderLevel: fields[5] as double,
      costPerUnit: fields[6] as double,
      lastUpdated: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MaterialInventoryModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.currentStock)
      ..writeByte(4)
      ..write(obj.unit)
      ..writeByte(5)
      ..write(obj.reorderLevel)
      ..writeByte(6)
      ..write(obj.costPerUnit)
      ..writeByte(7)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaterialInventoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
