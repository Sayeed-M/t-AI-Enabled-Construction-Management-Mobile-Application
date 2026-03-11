import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../projects/domain/project_model.dart';
import '../../projects/domain/milestone_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'widgets/milestone_card.dart';

class ClientMilestoneApprovalScreen extends ConsumerStatefulWidget {
  const ClientMilestoneApprovalScreen({super.key});

  @override
  ConsumerState<ClientMilestoneApprovalScreen> createState() =>
      _ClientMilestoneApprovalScreenState();
}

class _ClientMilestoneApprovalScreenState
    extends ConsumerState<ClientMilestoneApprovalScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Milestone Approvals')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
        builder: (context, Box<ProjectModel> box, _) {
          // Flatten all milestones from all client projects
          final clientUser = ref.watch(authProvider).value;

          if (clientUser == null) {
            return const Center(child: Text("Please login"));
          }

          final projects =
              box.values.where((p) => p.clientId == clientUser.id).toList();

          // Create a list of tuples (project, milestone)
          final milestones = <Map<String, dynamic>>[];
          for (var p in projects) {
            for (var m in p.milestones) {
              milestones.add({'project': p, 'milestone': m});
            }
          }

          // Filter to show pending first? or all?
          // Let's sort pending first
          milestones.sort((a, b) {
            final ma = a['milestone'] as MilestoneModel;
            final mb = b['milestone'] as MilestoneModel;
            if (ma.status == 'Pending' && mb.status != 'Pending') return -1;
            if (ma.status != 'Pending' && mb.status == 'Pending') return 1;
            return 0;
          });

          if (milestones.isEmpty) {
            return const Center(child: Text('No approvals found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: milestones.length,
            itemBuilder: (context, index) {
              final item = milestones[index];
              final ProjectModel project = item['project'];
              final MilestoneModel milestone = item['milestone'];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index == 0 ||
                      (milestones[index - 1]['project'] as ProjectModel).id !=
                          project.id)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        project.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ),
                  MilestoneCard(
                    milestone: milestone,
                    onApprove: () =>
                        _updateStatus(box, project, milestone, 'Approved'),
                    onReject: () =>
                        _updateStatus(box, project, milestone, 'Rejected'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _updateStatus(Box<ProjectModel> box, ProjectModel project,
      MilestoneModel milestone, String status) {
    // We need to update the specific milestone inside the list
    // MilestoneModel is immutable, so we create a new one, replace in list, save project

    final newMilestone = MilestoneModel(
        id: milestone.id,
        title: milestone.title,
        description: milestone.description,
        status: status,
        amount: milestone.amount,
        dueDate: milestone.dueDate,
        approvedAt: status == 'Approved' ? DateTime.now() : null);

    final newMilestones = List<MilestoneModel>.from(project.milestones);
    final index = newMilestones.indexWhere((m) => m.id == milestone.id);
    if (index != -1) {
      newMilestones[index] = newMilestone;
      final newProject = project.copyWith(milestones: newMilestones);
      box.put(project.id, newProject);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Milestone $status')));
    }
  }
}
