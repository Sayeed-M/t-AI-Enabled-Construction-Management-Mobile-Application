import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';

// Model imports
import 'features/projects/domain/project_model.dart';
import 'features/tasks/domain/task_model.dart';
import 'features/attendance/domain/attendance_model.dart';
import 'features/chat/domain/message_model.dart';
import 'features/materials/domain/material_model.dart';
import 'features/company/domain/company_model.dart';
import 'features/tools/domain/tool_request_model.dart';
import 'features/auth/domain/user_model.dart';
import 'features/reports/domain/report_model.dart';
import 'features/worker/domain/worker_model.dart';
import 'features/worker/domain/worker_request_model.dart';
import 'features/attendance/domain/worker_attendance_model.dart';
import 'features/timer/domain/worker_timer_model.dart';
import 'features/leave/domain/worker_leave_model.dart';
import 'features/wages/domain/worker_wage_model.dart';
import 'features/teams/domain/team_model.dart';
import 'services/auth/auth_service.dart';
import 'features/auth/data/auth_repository.dart';
import 'core/utils/data_seeder.dart';
import 'features/demo/domain/demo_story_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(ProjectModelAdapter());
  Hive.registerAdapter(TaskModelAdapter());
  Hive.registerAdapter(AttendanceModelAdapter());
  Hive.registerAdapter(MessageModelAdapter());
  Hive.registerAdapter(MaterialRequestModelAdapter());
  Hive.registerAdapter(CompanyModelAdapter());
  Hive.registerAdapter(ToolRequestModelAdapter());
  Hive.registerAdapter(ReportModelAdapter());
  Hive.registerAdapter(WorkerRequestModelAdapter());
  Hive.registerAdapter(WorkerAttendanceModelAdapter());
  Hive.registerAdapter(WorkerTimerModelAdapter());
  Hive.registerAdapter(WorkerLeaveModelAdapter());
  Hive.registerAdapter(WorkerWageModelAdapter());
  Hive.registerAdapter(WorkerModelAdapter());
  Hive.registerAdapter(TeamModelAdapter());
  Hive.registerAdapter(DemoStoryModelAdapter());

  // Open Boxes
  await Hive.openBox('sessionBox');
  await Hive.openBox<UserModel>('usersBox');
  await Hive.openBox<ProjectModel>('projectsBox');
  await Hive.openBox<TaskModel>('tasksBox');
  await Hive.openBox<AttendanceModel>('attendanceBox');
  await Hive.openBox<ReportModel>('reportsBox');

  // Clear corrupted box if needed during dev (User reported cast error)
  // We open as dynamic first to avoid cast error on iteration
  final rawMatBox = await Hive.openBox('materialRequestsBox');
  bool isCorrupted = false;
  if (rawMatBox.isNotEmpty) {
    try {
      // Check if any element is NOT a MaterialRequestModel (e.g. Map)
      if (rawMatBox.values.any((e) => e is! MaterialRequestModel)) {
        isCorrupted = true;
      }
    } catch (e) {
      isCorrupted = true;
    }
  }

  if (isCorrupted) {
    await rawMatBox.clear();
  }
  await rawMatBox.close(); // Close before re-opening strongly typed

  // Re-open strictly
  await Hive.openBox<MaterialRequestModel>('materialRequestsBox');
  await Hive.openBox<MessageModel>('messagesBox');
  await Hive.openBox<CompanyModel>('companyBox');
  await Hive.openBox<ToolRequestModel>('toolRequestsBox');
  await Hive.openBox<WorkerRequestModel>('workerRequestsBox');

  // await Hive.openBox<WorkerRequestModel>('workerRequestsBox'); // Duplicate removed
  await Hive.openBox<WorkerModel>('workersBox');
  await Hive.openBox<WorkerAttendanceModel>('workerAttendanceBox');
  await Hive.openBox<WorkerTimerModel>('workerTimerBox');
  await Hive.openBox<WorkerLeaveModel>('workerLeavesBox');
  await Hive.openBox<WorkerWageModel>('workerWagesBox');
  await Hive.openBox<TeamModel>('teamsBox');
  await Hive.openBox<DemoStoryModel>('demoStoriesBox');
  await Hive.openBox('safetyBox'); // Generic box for simple key-values
  await Hive.openBox('settingsBox'); // For Language preferences
  await Hive.openBox('sessionBox'); // For Auth session

  // Seed Users if empty
  await AuthService(AuthRepository()).seedUsers();

  // Seed Professional Demo Data (Projects/Tasks) for the demo users
  await DataSeeder.seedProfessionalData();

  runApp(
    const ProviderScope(
      child: ConstructorManApp(),
    ),
  );
}
