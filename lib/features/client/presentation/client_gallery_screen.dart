import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../tasks/domain/task_model.dart';
import '../../projects/domain/project_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'dart:io';

class ClientGalleryScreen extends ConsumerStatefulWidget {
  const ClientGalleryScreen({super.key});

  @override
  ConsumerState<ClientGalleryScreen> createState() =>
      _ClientGalleryScreenState();
}

class _ClientGalleryScreenState extends ConsumerState<ClientGalleryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Site Gallery')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
        builder: (context, Box<TaskModel> taskBox, _) {
          final currentUser = ref.watch(authProvider).value;

          if (currentUser == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // Get Client's Projects
          final projectBox = Hive.box<ProjectModel>('projectsBox');
          final clientProjectIds = projectBox.values
              .where((p) => p.clientId == currentUser.id)
              .map((p) => p.id)
              .toSet();

          // Collect photos from tasks belonging to those projects
          final List<String> photos = [];
          for (var task in taskBox.values) {
            if (clientProjectIds.contains(task.projectId)) {
              photos.addAll(task.progressPhotos);
            }
          }

          if (photos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_album_outlined,
                      size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No photos yet for your projects.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 4, mainAxisSpacing: 4),
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photoPath = photos[index];
              return GestureDetector(
                onTap: () => _viewPhoto(context, photoPath),
                child: Hero(
                  tag: photoPath,
                  child: Image.file(File(photoPath),
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image))),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _viewPhoto(BuildContext context, String path) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => Scaffold(
                  appBar: AppBar(
                      backgroundColor: Colors.black,
                      iconTheme: const IconThemeData(color: Colors.white)),
                  backgroundColor: Colors.black,
                  body: Center(
                    child: Hero(
                      tag: path,
                      child: Image.file(File(path)),
                    ),
                  ),
                )));
  }
}
