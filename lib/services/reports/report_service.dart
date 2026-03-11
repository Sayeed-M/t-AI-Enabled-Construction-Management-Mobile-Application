import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/reports/domain/daily_report_model.dart';

final reportServiceProvider = Provider<ReportService>((ref) {
  return ReportService();
});

class ReportService {
  static const String _boxName = 'dailyReportsBox';

  Future<Box<DailyReportModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<DailyReportModel>(_boxName);
    } else {
      return await Hive.openBox<DailyReportModel>(_boxName);
    }
  }

  Future<void> submitReport(DailyReportModel report) async {
    final box = await _box;
    await box.put(report.id, report);
  }

  Future<List<DailyReportModel>> getReportsForProject(int projectId) async {
    final box = await _box;
    return box.values.where((r) => r.projectId == projectId).toList();
  }
}
