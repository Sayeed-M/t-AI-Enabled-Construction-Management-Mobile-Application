import '../../attendance/domain/worker_attendance_model.dart';

class WageService {
  /// Calculate total hours worked from attendance records
  double calculateTotalHours(List<WorkerAttendanceModel> attendanceRecords) {
    double totalHours = 0.0;

    for (final record in attendanceRecords) {
      if (record.logoutTime != null) {
        final duration = record.logoutTime!.difference(record.loginTime);
        totalHours += duration.inMinutes / 60.0;
      }
    }

    return totalHours;
  }

  /// Calculate wages based on hourly rate and hours worked
  double calculateWages({
    required double hourlyRate,
    required double hoursWorked,
    double overtimeRate = 1.5,
    double regularHoursLimit = 8.0,
  }) {
    double regularPay = 0.0;
    double overtimePay = 0.0;

    if (hoursWorked <= regularHoursLimit) {
      regularPay = hoursWorked * hourlyRate;
    } else {
      regularPay = regularHoursLimit * hourlyRate;
      final overtimeHours = hoursWorked - regularHoursLimit;
      overtimePay = overtimeHours * hourlyRate * overtimeRate;
    }

    return regularPay + overtimePay;
  }

  /// Calculate daily wage for a worker
  double calculateDailyWage({
    required WorkerAttendanceModel attendance,
    required double hourlyRate,
  }) {
    if (attendance.logoutTime == null) {
      return 0.0;
    }

    final duration = attendance.logoutTime!.difference(attendance.loginTime);
    final hoursWorked = duration.inMinutes / 60.0;

    return calculateWages(hourlyRate: hourlyRate, hoursWorked: hoursWorked);
  }

  /// Calculate period wage (e.g., weekly, monthly)
  Map<String, double> calculatePeriodWage({
    required List<WorkerAttendanceModel> periodAttendance,
    required double hourlyRate,
  }) {
    double totalRegularHours = 0.0;
    double totalOvertimeHours = 0.0;
    double totalWage = 0.0;

    for (final attendance in periodAttendance) {
      if (attendance.logoutTime != null) {
        final duration =
            attendance.logoutTime!.difference(attendance.loginTime);
        final hoursWorked = duration.inMinutes / 60.0;

        if (hoursWorked <= 8.0) {
          totalRegularHours += hoursWorked;
        } else {
          totalRegularHours += 8.0;
          totalOvertimeHours += (hoursWorked - 8.0);
        }

        totalWage += calculateDailyWage(
          attendance: attendance,
          hourlyRate: hourlyRate,
        );
      }
    }

    return {
      'regularHours': totalRegularHours,
      'overtimeHours': totalOvertimeHours,
      'totalHours': totalRegularHours + totalOvertimeHours,
      'totalWage': totalWage,
    };
  }

  /// Get current month attendance for wage calculation
  List<WorkerAttendanceModel> getCurrentMonthAttendance(
    List<WorkerAttendanceModel> allAttendance,
  ) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    return allAttendance.where((attendance) {
      final date = attendance.date;
      return date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
          date.isBefore(lastDayOfMonth.add(const Duration(days: 1)));
    }).toList();
  }

  /// Get current week attendance for wage calculation
  List<WorkerAttendanceModel> getCurrentWeekAttendance(
    List<WorkerAttendanceModel> allAttendance,
  ) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    return allAttendance.where((attendance) {
      final date = attendance.date;
      return date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          date.isBefore(weekEnd.add(const Duration(days: 1)));
    }).toList();
  }
}
