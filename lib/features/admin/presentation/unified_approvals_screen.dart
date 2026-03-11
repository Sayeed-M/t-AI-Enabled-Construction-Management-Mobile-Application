import 'package:flutter/material.dart';
import '../../materials/presentation/materials_approval_screen.dart';
import '../../tools/presentation/tool_requests_screen.dart';
import '../../finance/presentation/finance_requests_screen.dart';
import '../../leave/presentation/leave_approval_screen.dart';

class UnifiedApprovalsScreen extends StatelessWidget {
  const UnifiedApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Approvals'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Materials'),
              Tab(text: 'Tools'),
              Tab(text: 'Leaves'),
              Tab(text: 'Finance'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            // Reusing existing Materials Approval Screen
            MaterialsApprovalScreen(),

            // Tools Approvals
            ToolRequestsScreen(isEmbedded: true),

            // Leave Approvals
            LeaveApprovalScreen(isEmbedded: true),

            // Finance Requests
            FinanceRequestsScreen(isEmbedded: true),
          ],
        ),
      ),
    );
  }
}
