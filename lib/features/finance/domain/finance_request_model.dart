import 'package:hive/hive.dart';

part 'finance_request_model.g.dart';

@HiveType(typeId: 25)
class FinanceRequestModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String requesterId;

  @HiveField(4)
  final String requesterName;

  @HiveField(5)
  final String reason;

  @HiveField(6)
  final String status; // pending, approved, rejected

  @HiveField(7)
  final DateTime requestedAt;

  @HiveField(8)
  final DateTime? decisionDate;

  FinanceRequestModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.requesterId,
    required this.requesterName,
    required this.reason,
    required this.status,
    required this.requestedAt,
    this.decisionDate,
  });

  FinanceRequestModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? requesterId,
    String? requesterName,
    String? reason,
    String? status,
    DateTime? requestedAt,
    DateTime? decisionDate,
  }) {
    return FinanceRequestModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      decisionDate: decisionDate ?? this.decisionDate,
    );
  }
}
