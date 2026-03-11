// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_request_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FinanceRequestModelAdapter extends TypeAdapter<FinanceRequestModel> {
  @override
  final int typeId = 25;

  @override
  FinanceRequestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FinanceRequestModel(
      id: fields[0] as String,
      title: fields[1] as String,
      amount: fields[2] as double,
      requesterId: fields[3] as String,
      requesterName: fields[4] as String,
      reason: fields[5] as String,
      status: fields[6] as String,
      requestedAt: fields[7] as DateTime,
      decisionDate: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FinanceRequestModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.requesterId)
      ..writeByte(4)
      ..write(obj.requesterName)
      ..writeByte(5)
      ..write(obj.reason)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.requestedAt)
      ..writeByte(8)
      ..write(obj.decisionDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinanceRequestModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
