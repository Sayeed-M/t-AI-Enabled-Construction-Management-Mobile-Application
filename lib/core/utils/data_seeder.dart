import 'package:hive_flutter/hive_flutter.dart';
import '../../features/projects/domain/project_model.dart';
import '../../features/tasks/domain/task_model.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/attendance/domain/attendance_model.dart';

class DataSeeder {
  static Future<void> seedProfessionalData() async {
    final projectBox = Hive.box<ProjectModel>('projectsBox');
    final taskBox = Hive.box<TaskModel>('tasksBox');
    final userBox = Hive.box<UserModel>('usersBox');

    // 1. Get the demo users we just created
    // We assume AuthService.seedUsers() has run.
    UserModel? admin = _findUser(userBox, 'a@com');
    UserModel? engineer = _findUser(userBox, 'e@com');
    UserModel? worker = _findUser(userBox, 'w@com');
    UserModel? client = _findUser(userBox, 'c@mail');

    if (admin == null || engineer == null || worker == null || client == null) {
      // Users might not be seeded yet if ran concurrently, but main awaits seedUsers.
      // If null, we skip.
      return;
    }

    // 2. Check if "Luxury Apartment Complex" project exists
    if (projectBox.values.any((p) => p.title == 'Luxury Apartment Complex')) {
      return; // Already seeded
    }

    // 3. Create Demo Project
    final project = ProjectModel(
      id: 101, // Fixed ID for demo
      title: 'Luxury Apartment Complex',
      description: 'High-end residential complex with modern amenities.',
      location: '123 Skyline Ave, Metro City',
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      estimatedCompletion: DateTime.now().add(const Duration(days: 300)),
      status: 'In Progress',
      clientId: client.id,
      // managerId: admin.id, // Removed as not in model
      budget: 5000000.0,
      budgetUsed: 1200000.0,
      progress: 35.0,
      assignedEngineerIds: [engineer.id], // Fixed parameter name
      // workerIds: [worker.id], // Removed as not in model
      photos: [], // Fixed parameter name
      taskIds: [101, 102, 103], // Added missing required param
      createdAt: DateTime.now(), // Added missing required param
      updatedAt: DateTime.now(), // Added missing required param
    );

    await projectBox.add(project);

    // 4. Create Tasks for Engineer
    final task1 = TaskModel(
      id: 101, // Changed to int
      projectId: project.id,
      title: 'Inspect Foundation Work',
      description: 'Verify the concrete curing and reinforcement quality.',
      assigneeId: engineer.id,
      status: 'pending',
      deadline:
          DateTime.now().add(const Duration(days: 2)), // Fixed parameter name
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(), // Added missing required param
    );

    final task2 = TaskModel(
      id: 102, // Changed to int
      projectId: project.id,
      title: 'Approve Material Request #405',
      description: 'Review pending cement and steel request.',
      assigneeId: engineer.id,
      status: 'inProgress',
      deadline: DateTime.now(), // Fixed parameter name
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(), // Added missing required param
    );

    await taskBox.add(task1);
    await taskBox.add(task2);

    // 5. Create Tasks for Worker
    final task3 = TaskModel(
      id: 103, // Changed to int
      projectId: project.id,
      title: 'Excavate Sector B',
      description: 'Complete excavation for the pool area.',
      assigneeId: worker.id,
      assignedWorkerIds: [worker.id.toString()], // String list
      status: 'inProgress',
      deadline:
          DateTime.now().add(const Duration(days: 5)), // Fixed parameter name
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(), // Added missing required param
    );

    await taskBox.add(task3);

    // 6. Seed Attendance for Worker (so Engineer can see it)
    final attendanceBox = Hive.box<AttendanceModel>('attendanceBox');

    // Check if attendance already exists
    if (!attendanceBox.values.any((a) => a.workerId == worker.id.toString())) {
      final today = DateTime.now();

      // Record 1: Today Check-in
      await attendanceBox.add(AttendanceModel(
        id: 1001,
        workerId: worker.id.toString(),
        projectId: project.id,
        checkIn: DateTime(today.year, today.month, today.day, 8, 30),
        checkOut: null, // Still working
        gpsLatitude: 37.7749,
        gpsLongitude: -122.4194,
      ));

      // Record 2: Yesterday (Completed)
      final yesterday = today.subtract(const Duration(days: 1));
      await attendanceBox.add(AttendanceModel(
        id: 1000,
        workerId: worker.id.toString(),
        projectId: project.id,
        checkIn: DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 0),
        checkOut:
            DateTime(yesterday.year, yesterday.month, yesterday.day, 17, 0),
        gpsLatitude: 37.7749,
        gpsLongitude: -122.4194,
      ));
    }

    // 7. Add More Tasks for Engineer (To Do List)
    if (!taskBox.values
        .any((t) => t.title == 'Review Architectural Blueprints')) {
      await taskBox.add(TaskModel(
        id: 104,
        projectId: project.id,
        title: 'Review Architectural Blueprints',
        description: 'Check for discrepancies in the new layout update.',
        assigneeId: engineer.id,
        status: 'todo', // Specifically for "To Do"
        deadline: DateTime.now().add(const Duration(days: 3)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      await taskBox.add(TaskModel(
        id: 105,
        projectId: project.id,
        title: 'Safety Equipment Audit',
        description: 'Ensure all workers have access to newer helmets.',
        assigneeId: engineer.id,
        status: 'todo',
        deadline: DateTime.now().add(const Duration(days: 1)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }
  }

  static UserModel? _findUser(Box<UserModel> box, String email) {
    try {
      return box.values.firstWhere((u) => u.email == email);
    } catch (e) {
      return null;
    }
  }
}
