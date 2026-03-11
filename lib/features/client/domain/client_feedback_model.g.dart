// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_feedback_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ClientFeedbackModelAdapter extends TypeAdapter<ClientFeedbackModel> {
  @override
  final int typeId = 24;

  @override
  ClientFeedbackModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ClientFeedbackModel(
      id: fields[0] as String,
      projectId: fields[1] as String,
      clientId: fields[2] as String,
      message: fields[3] as String,
      timestamp: fields[4] as DateTime,
      status: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ClientFeedbackModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.projectId)
      ..writeByte(2)
      ..write(obj.clientId)
      ..writeByte(3)
      ..write(obj.message)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClientFeedbackModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
