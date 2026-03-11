import 'package:hive/hive.dart';

part 'worker_wage_model.g.dart';

@HiveType(typeId: 14)
class WorkerWageModel {
  @HiveField(0)
  final int workerId;

  @HiveField(1)
  final String wageType; // Hourly, Daily, Monthly

  @HiveField(2)
  final double baseRate; // Rate per hour/day/month

  @HiveField(3)
  final double overtimeRate; // Rate per hour

  @HiveField(4)
  final String currency;

  @HiveField(5)
  final DateTime updatedAt;

  WorkerWageModel({
    required this.workerId,
    required this.wageType,
    required this.baseRate,
    this.overtimeRate = 0.0,
    this.currency = 'USD',
    required this.updatedAt,
  });
}
