import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/language/language_controller.dart';
import 'core/widgets/role_guard.dart';
import 'features/splash/presentation/splash_screen.dart';

// Feature Imports
// Feature Imports
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/signup_screen.dart';
import 'features/dashboard/presentation/admin_dashboard.dart';
import 'features/dashboard/presentation/engineer_dashboard.dart';
import 'features/dashboard/presentation/client_dashboard.dart';
import 'features/dashboard/presentation/worker_dashboard.dart';
import 'features/projects/presentation/project_list_screen.dart';
import 'features/projects/presentation/create_project_screen.dart';

import 'features/tasks/presentation/task_board_screen.dart';
import 'features/attendance/presentation/attendance_scan_screen.dart';
import 'features/attendance/presentation/attendance_history_screen.dart';
import 'features/issues/presentation/issues_screen.dart';

// Admin Imports
import 'features/admin/presentation/unified_approvals_screen.dart';
import 'features/admin/presentation/admin_notifications_screen.dart';
import 'features/materials/presentation/material_approval_screen.dart';
import 'features/profile/presentation/profile_page.dart';
import 'features/profile/presentation/edit_profile_screen.dart';

// Engineer Module Imports
import 'features/projects/presentation/engineer_projects_screen.dart';
import 'features/projects/presentation/engineer_project_detail_screen.dart';
import 'features/reports/presentation/engineer_daily_report_screen.dart';
import 'features/issues/presentation/engineer_issue_list_screen.dart';

import 'features/issues/presentation/engineer_issue_create_screen.dart';
import 'features/issues/presentation/engineer_issue_detail_screen.dart';
import 'features/materials/presentation/materials_request_screen.dart';
import 'features/materials/presentation/material_request_detail_screen.dart';
import 'features/profile/presentation/engineer_profile_screen.dart';

// Client Module Imports
import 'features/client/presentation/client_project_list_screen.dart';
import 'features/client/presentation/client_feedback_screen.dart';

// Worker Module Imports
import 'features/worker/presentation/worker_task_list_screen.dart';
import 'features/leave/presentation/leave_request_screen.dart';
import 'features/teams/presentation/worker_team_view.dart';
import 'features/wages/presentation/worker_wage_summary.dart';
import 'features/attendance/presentation/worker_attendance_calendar.dart';
import 'features/worker/presentation/worker_qr_checkin_screen.dart';
import 'features/worker/presentation/worker_attendance_history_screen.dart';
import 'features/worker/presentation/worker_safety_checklist_screen.dart';
import 'features/worker/presentation/worker_profile_screen.dart';
import 'features/worker/presentation/worker_chat_screen.dart';
import 'features/worker/presentation/worker_daily_summary_screen.dart';
import 'features/worker/presentation/worker_task_detail_screen.dart';

// Materials Module Imports - Consolidated
import 'features/materials/presentation/create_material_request_screen.dart';
import 'features/materials/presentation/materials_inventory_screen.dart';
import 'features/materials/presentation/materials_history_screen.dart';
import 'features/materials/presentation/material_bill_upload_screen.dart';
import 'features/tools/presentation/tool_requests_screen.dart';
import 'features/tools/presentation/tool_inventory_screen.dart';
import 'features/tools/presentation/tool_return_screen.dart';
import 'features/chat/presentation/engineer_chat_screen.dart';

// Model Imports
import 'features/projects/domain/project_model.dart';
import 'features/issues/domain/issue_model.dart';
import 'features/materials/domain/material_model.dart'; // Contains MaterialRequestModel
import 'features/tasks/domain/task_model.dart';

// Admin Screens
import 'features/admin/presentation/user_management_screen.dart';
import 'features/admin/presentation/company_setup_screen.dart';
import 'features/admin/presentation/assign_engineer_screen.dart';
import 'features/admin/presentation/admin_settings_screen.dart';
import 'features/admin/presentation/tool_approval_screen.dart';
import 'features/admin/presentation/worker_request_approval_screen.dart';
import 'features/admin/presentation/financial_overview_screen.dart';
import 'features/reports/presentation/admin_reports_screen.dart';

// Client Screens
import 'features/client/presentation/client_project_detail_screen.dart';
import 'features/client/presentation/client_milestone_approval_screen.dart';
import 'features/client/presentation/client_document_viewer_screen.dart';
import 'features/client/presentation/client_messages_screen.dart';
import 'features/client/presentation/client_progress_screen.dart';
import 'features/client/presentation/client_files_screen.dart';
import 'features/client/presentation/client_notifications_screen.dart';
import 'features/client/presentation/client_budget_screen.dart';
import 'features/client/presentation/client_reports_screen.dart';
import 'features/client/presentation/client_gallery_screen.dart';
import 'features/client/presentation/client_ai_insights_screen.dart';
import 'features/client/presentation/client_location_weather_screen.dart';

// QR & Attendance Screens
import 'features/attendance/presentation/engineer_qr_gen_screen.dart';
import 'features/attendance/presentation/worker_qr_scan_screen.dart';
import 'features/attendance/presentation/engineer_attendance_list.dart';

// Teams & Wages Screens
import 'features/teams/presentation/team_management_screen.dart';
import 'features/wages/presentation/wage_config_screen.dart';
import 'features/demo/presentation/demo_stories_screen.dart';

import 'l10n/app_localizations.dart';

class ConstructorManApp extends ConsumerWidget {
  const ConstructorManApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(languageProvider);

    return MaterialApp(
      title: 'Constructor Man',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // darkTheme: AppTheme.darkTheme,
      // themeMode: ThemeMode.system,

      // Locale & Localization
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      initialRoute: '/splash',
      routes: {
        // Splash
        '/splash': (context) => const SplashScreen(),

        // Auth
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),

        // Dashboards
        '/adminDashboard': (context) => const AdminDashboard(),
        '/engineerDashboard': (context) => const EngineerDashboard(),
        '/clientDashboard': (context) => const ClientDashboard(),
        '/workerDashboard': (context) => const WorkerDashboard(),

        // Projects
        '/projectList': (context) => const ProjectListScreen(),
        '/createProject': (context) => const CreateProjectScreen(),

        // Tasks
        '/taskBoard': (context) => const TaskBoardScreen(),

        // Attendance
        '/attendanceScan': (context) => const AttendanceScanScreen(),
        '/attendanceHistory': (context) => const AttendanceHistoryScreen(),

        // Demo Features
        '/issues': (context) => const IssuesScreen(),
        // Mobile UI Module
        '/profile': (context) => const ProfilePage(),
        '/editProfile': (context) => const EditProfileScreen(),

        // Engineer Module
        '/engineerProjects': (context) => const RoleGuard(
            allowedRoles: ['engineer', 'admin'],
            child: EngineerProjectsScreen()),
        '/engineerProjectDetail': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as ProjectModel;
          return RoleGuard(
              allowedRoles: const ['engineer', 'admin'],
              child: EngineerProjectDetailScreen(project: args));
        },
        '/engineerDailyReport': (context) => const RoleGuard(
            allowedRoles: ['engineer', 'admin'],
            child: EngineerDailyReportScreen()),
        '/engineerIssues': (context) => const RoleGuard(
            allowedRoles: ['engineer', 'admin'],
            child: EngineerIssueListScreen()),
        '/engineerIssueCreate': (context) => const RoleGuard(
            allowedRoles: ['engineer', 'admin'],
            child: EngineerIssueCreateScreen()),
        '/engineerIssueDetail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as IssueModel;
          return RoleGuard(
              allowedRoles: const ['engineer', 'admin'],
              child: EngineerIssueDetailScreen(issue: args));
        },
        '/materialRequests': (context) => const RoleGuard(
            allowedRoles: ['engineer', 'admin', 'worker'],
            child:
                MaterialsRequestScreen()), // Workers might request too? "Materials (Request Materials)" is allowed for engineer.
        '/materialRequestDetail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as MaterialRequestModel;
          return MaterialRequestDetailScreen(request: args);
        },
        '/engineerProfile': (context) => const RoleGuard(
            allowedRoles: ['engineer'], child: EngineerProfileScreen()),

        // Client Module
        '/clientProjects': (context) => const ClientProjectListScreen(),
        '/clientProjectDetail': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as ProjectModel;
          return ClientProjectDetailScreen(project: args);
        },
        '/clientApprovals': (context) => const ClientMilestoneApprovalScreen(),
        '/clientDocuments': (context) => const ClientDocumentViewerScreen(),
        '/clientMessages': (context) => const ClientMessagesScreen(),
        '/clientProgress': (context) => const ClientProgressScreen(),
        '/clientFiles': (context) => const ClientFilesScreen(),
        '/clientNotifications': (context) => const ClientNotificationsScreen(),
        '/clientBudget': (context) => const ClientBudgetScreen(),
        '/clientReports': (context) => const ClientReportsScreen(),
        '/clientGallery': (context) => const ClientGalleryScreen(),
        '/clientAI': (context) => const ClientAIInsightsScreen(),
        '/clientWeather': (context) => const ClientLocationWeatherScreen(),
        '/clientFeedback': (context) => const ClientFeedbackScreen(),

        // Worker Module
        '/workerTasks': (context) => const WorkerTaskListScreen(),
        '/workerChat': (context) => const WorkerChatScreen(
            projectId: 1, projectName: 'Demo Project'), // Default project match
        '/workerDailySummary': (context) => const WorkerDailySummaryScreen(),
        '/workerQR': (context) => const WorkerQRCheckInScreen(),
        '/showQR': (context) =>
            const WorkerQRCheckInScreen(), // Alias for user request
        '/workerAttendanceHistory': (context) =>
            const WorkerAttendanceHistoryScreen(), // Alias
        '/workerAttendance': (context) => const WorkerAttendanceHistoryScreen(),
        '/workerSafety': (context) => const WorkerSafetyChecklistScreen(),
        '/workerProfile': (context) => const WorkerProfileScreen(),
        '/workerTaskDetail': (context) {
          // Placeholder or actual screen
          // Use 'Object?' to safely handle potential null or mismatched arguments
          final args = ModalRoute.of(context)!.settings.arguments;
          if (args is TaskModel) {
            return WorkerTaskDetailScreen(task: args);
          }
          return const Scaffold(
              body: Center(child: Text('Error: Task argument missing')));
        },
        '/uploadWorkerProgress': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          if (args is TaskModel) {
            return WorkerTaskDetailScreen(task: args);
          }
          return const WorkerTaskListScreen();
        },

        // Materials Module Routes
        '/createMaterialRequest': (context) =>
            const CreateMaterialRequestScreen(),
        '/materialsApproval': (context) => const MaterialApprovalScreen(),
        '/materialsInventory': (context) => const MaterialsInventoryScreen(),
        '/unifiedApprovals': (context) => const UnifiedApprovalsScreen(),
        '/materialsHistory': (context) => const MaterialsHistoryScreen(),
        '/toolRequests': (context) => const ToolRequestsScreen(),
        '/toolsInventory': (context) => const ToolInventoryScreen(),
        '/toolReturns': (context) => const ToolReturnScreen(),
        '/materialBillUpload': (context) => const MaterialBillUploadScreen(),
        '/engineerChat': (context) =>
            const EngineerChatScreen(), // Corrected last item

        // Admin Module Routes
        '/userManagement': (context) => const UserManagementScreen(),
        '/companySetup': (context) => const CompanySetupScreen(),
        '/assignEngineer': (context) => const AssignEngineerScreen(),
        '/adminSettings': (context) => const AdminSettingsScreen(),
        '/toolApproval': (context) => const ToolApprovalScreen(),
        '/workerRequestApproval': (context) =>
            const WorkerRequestApprovalScreen(),
        '/financialOverview': (context) => const FinancialOverviewScreen(),
        '/materialApprovals': (context) => const MaterialApprovalScreen(),
        '/adminReports': (context) => const AdminReportsScreen(),
        '/adminNotifications': (context) => const AdminNotificationsScreen(),

        // -- Ecosystem Updates --
        '/generateQR': (context) => const EngineerQRGenScreen(),
        '/scanQR': (context) => const WorkerQRScanScreen(),
        '/workerLeave': (context) => const LeaveRequestScreen(),

        // Teams Module
        '/teamManagement': (context) => const TeamManagementScreen(),
        '/workerTeam': (context) => const WorkerTeamViewScreen(),

        // Wages Module
        '/wageConfig': (context) => const WageConfigScreen(),
        '/workerWages': (context) => const WorkerWageSummaryScreen(),

        // Attendance Module
        '/workerAttendanceCalendar': (context) =>
            const WorkerAttendanceCalendar(),
        '/engineerAttendanceList': (context) => const EngineerAttendanceList(),

        // Demo
        '/demoStories': (context) => const DemoStoriesScreen(),
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
      },
    );
  }
}
