import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/material_model.dart';
import '../../auth/domain/user_model.dart';
import 'widgets/materials_widgets.dart';

class MaterialsRequestScreen extends StatefulWidget {
  const MaterialsRequestScreen({super.key});

  @override
  State<MaterialsRequestScreen> createState() => _MaterialsRequestScreenState();
}

class _MaterialsRequestScreenState extends State<MaterialsRequestScreen> {
  String _filterStatus = 'All'; // All, Pending, Approved, Rejected

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material Requests')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/createMaterialRequest');
        },
        label: const Text('Request New'),
        icon: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children:
                  ['All', 'Pending', 'Approved', 'Rejected'].map((status) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(status),
                    selected: _filterStatus == status,
                    onSelected: (val) {
                      setState(() => _filterStatus = status);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable:
                  Hive.box<MaterialRequestModel>('materialRequestsBox')
                      .listenable(),
              builder: (context, Box<MaterialRequestModel> box, _) {
                final userBox = Hive.box<UserModel>('usersBox');
                // For Engineer View, we filter by their ID
                // Mocking getting "Current User" from box based on "role=engineer" for demo
                // In real app, standard Auth Provider
                final currentUser = userBox.values.firstWhere(
                    (u) => u.role.toLowerCase() == 'engineer',
                    orElse: () => UserModel(
                        id: -1,
                        name: 'Guest',
                        role: 'Guest',
                        password: '',
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now()));

                final requests = box.values
                    .where((r) =>
                        currentUser.id == -1 ||
                        r.requesterId == currentUser.id) // Filter by user
                    .where((r) {
                  if (_filterStatus == 'All') return true;
                  return r.status == _filterStatus;
                }).toList()
                  ..sort((a, b) =>
                      b.createdAt.compareTo(a.createdAt)); // Newest first

                if (requests.isEmpty) {
                  return const Center(child: Text('No requests found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return MaterialRequestCard(
                      request: request,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/materialRequestDetail',
                          arguments: request, // Pass model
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
