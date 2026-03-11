// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_report_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyReportModelAdapter extends TypeAdapter<DailyReportModel> {
  @override
  final int typeId = 30;

  @override
  DailyReportModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyReportModel(
      id: fields[0] as String,
      projectId: fields[1] as int,
      date: fields[2] as DateTime,
      attendanceSummary: fields[3] as String,
      tasksCompleted: (fields[4] as List).cast<String>(),
      materialsUsed: (fields[5] as List).cast<String>(),
      issues: (fields[6] as List).cast<String>(),
      photos: (fields[7] as List).cast<String>(),
      weatherData: (fields[8] as Map).cast<String, dynamic>(),
      aiInsights: (fields[9] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyReportModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.projectId)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.attendanceSummary)
      ..writeByte(4)
      ..write(obj.tasksCompleted)
      ..writeByte(5)
      ..write(obj.materialsUsed)
      ..writeByte(6)
      ..write(obj.issues)
      ..writeByte(7)
      ..write(obj.photos)
      ..writeByte(8)
      ..write(obj.weatherData)
      ..writeByte(9)
      ..write(obj.aiInsights);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyReportModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
