import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/material_model.dart';
import 'widgets/materials_widgets.dart';

class MaterialsHistoryScreen extends StatefulWidget {
  const MaterialsHistoryScreen({super.key});

  @override
  State<MaterialsHistoryScreen> createState() => _MaterialsHistoryScreenState();
}

class _MaterialsHistoryScreenState extends State<MaterialsHistoryScreen> {
  // Simple All/Approved/Rejected filter like Engineer screen but global
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Filter: '),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _filter,
                  items: ['All', 'Approved', 'Rejected']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _filter = val!),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable:
                  Hive.box<MaterialRequestModel>('materialsBox').listenable(),
              builder: (context, Box<MaterialRequestModel> box, _) {
                final fullLog = box.values
                    .where((r) => _filter == 'All' || r.status == _filter)
                    .toList()
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                if (fullLog.isEmpty) {
                  return const Center(child: Text('No history available'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: fullLog.length,
                  itemBuilder: (context, index) {
                    final request = fullLog[index];
                    return MaterialRequestCard(
                      request: request,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/materialRequestDetail',
                          arguments: request,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
