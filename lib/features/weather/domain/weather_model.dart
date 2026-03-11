import 'package:hive/hive.dart';

part 'weather_model.g.dart';

@HiveType(typeId: 35)
class WeatherModel {
  @HiveField(0)
  final double temp;

  @HiveField(1)
  final String condition;

  @HiveField(2)
  final int rainfallChance;

  @HiveField(3)
  final String riskLevel; // 'None', 'Low', 'High'

  @HiveField(4)
  final DateTime date;

  WeatherModel({
    required this.temp,
    required this.condition,
    required this.rainfallChance,
    required this.riskLevel,
    required this.date,
  });
}
