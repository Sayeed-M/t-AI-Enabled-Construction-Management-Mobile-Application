import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../projects/domain/project_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class ClientFilesScreen extends ConsumerStatefulWidget {
  final String? projectId;
  const ClientFilesScreen({super.key, this.projectId});

  @override
  ConsumerState<ClientFilesScreen> createState() => _ClientFilesScreenState();
}

class _ClientFilesScreenState extends ConsumerState<ClientFilesScreen> {
  String _searchQuery = '';
  String _selectedFileType = 'All';

  final List<String> _fileTypes = [
    'All',
    'Blueprints',
    'Reports',
    'Photos',
    'Documents'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.projectId != null
          ? null
          : AppBar(
              title: const Text('Construction Files'),
            ),
      body: Column(
        children: [
          // Search and Filter Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search files...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
                const SizedBox(height: 12),
                // File Type Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _fileTypes.map((type) {
                      final isSelected = _selectedFileType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(type),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFileType = type;
                            });
                          },
                          selectedColor: Theme.of(context)
                              .primaryColor
                              .withValues(alpha: 0.2),
                          checkmarkColor: Theme.of(context).primaryColor,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Files List
          Expanded(
            child: ValueListenableBuilder(
              valueListenable:
                  Hive.box<ProjectModel>('projectsBox').listenable(),
              builder: (context, Box<ProjectModel> box, _) {
                // Get Current Client
                final clientUser = ref.watch(authProvider).value;

                if (clientUser == null) {
                  return const Center(child: Text("Please login"));
                }

                final projects = box.values
                    .where((p) =>
                        (p.clientId == clientUser.id || p.clientId == null) &&
                        (widget.projectId == null ||
                            p.id.toString() == widget.projectId))
                    .toList();

                // Generate mock file data based on projects
                final files = _generateMockFiles(projects);

                // Filter files
                var filteredFiles = files
                    .where((file) => file['name']
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase()))
                    .toList();

                if (_selectedFileType != 'All') {
                  filteredFiles = filteredFiles
                      .where((file) => file['type'] == _selectedFileType)
                      .toList();
                }

                if (filteredFiles.isEmpty) {
                  return const Center(child: Text('No files found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredFiles.length,
                  itemBuilder: (context, index) {
                    final file = filteredFiles[index];
                    return _buildFileCard(file);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _generateMockFiles(List<ProjectModel> projects) {
    final files = <Map<String, dynamic>>[];

    for (final project in projects) {
      if (project.documents.isEmpty) continue;

      for (final docPath in project.documents) {
        final fileName = docPath.split(RegExp(r'[/\\]')).last;
        final extension = fileName.split('.').last.toLowerCase();

        String type = 'Documents';
        IconData icon = Icons.insert_drive_file;
        Color color = Colors.grey;

        if (['jpg', 'jpeg', 'png'].contains(extension)) {
          type = 'Photos';
          icon = Icons.image;
          color = Colors.green;
        } else if (['pdf'].contains(extension)) {
          // Naive heuristic: if filename contains "plan" it's blueprint, else report/doc
          if (fileName.toLowerCase().contains('plan') ||
              fileName.toLowerCase().contains('blueprint')) {
            type = 'Blueprints';
            icon = Icons.map;
            color = Colors.blue;
          } else {
            type = 'Reports';
            icon = Icons.picture_as_pdf;
            color = Colors.red;
          }
        }

        files.add({
          'name': fileName,
          'path': docPath,
          'type': type,
          'project': project.title,
          'size':
              'Unknown', // File size requires IO, skipping for speed/web-safe
          'date': project.createdAt, // Using project creation date as fallback
          'icon': icon,
          'color': color,
        });
      }
    }

    // Sort by date, newest first
    files.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

    return files;
  }

  Widget _buildFileCard(Map<String, dynamic> file) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: (file['color'] as Color).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            file['icon'] as IconData,
            color: file['color'] as Color,
            size: 28,
          ),
        ),
        title: Text(
          file['name'] as String,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              file['project'] as String,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  file['size'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  ' • ',
                  style: TextStyle(color: Colors.grey[500]),
                ),
                Text(
                  _formatDate(file['date'] as DateTime),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'view':
                _viewFile(file);
                break;
              case 'download':
                _downloadFile(file);
                break;
              case 'share':
                _shareFile(file);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'view', child: Text('View')),
            const PopupMenuItem(value: 'download', child: Text('Download')),
            const PopupMenuItem(value: 'share', child: Text('Share')),
          ],
        ),
        onTap: () => _viewFile(file),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _viewFile(Map<String, dynamic> file) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${file['name']}')),
    );
    // In a real app, open the file viewer
  }

  void _downloadFile(Map<String, dynamic> file) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloading ${file['name']}')),
    );
    // In a real app, download the file
  }

  void _shareFile(Map<String, dynamic> file) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing ${file['name']}')),
    );
    // In a real app, share the file
  }
}
