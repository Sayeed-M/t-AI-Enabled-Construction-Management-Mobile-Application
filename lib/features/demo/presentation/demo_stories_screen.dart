import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/demo_story_model.dart';
import '../data/demo_data_seeder.dart';
import '../services/doc_export_service.dart';
import 'demo_story_detail_screen.dart';

class DemoStoriesScreen extends StatefulWidget {
  const DemoStoriesScreen({super.key});

  @override
  State<DemoStoriesScreen> createState() => _DemoStoriesScreenState();
}

class _DemoStoriesScreenState extends State<DemoStoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo Stories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Export DOC',
            onPressed: _exportDoc,
          ),
          IconButton(
            icon: const Icon(Icons.people_alt),
            tooltip: 'Load Demo Accounts',
            onPressed: _seedAccounts,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<DemoStoryModel>('demoStoriesBox').listenable(),
        builder: (context, Box<DemoStoryModel> box, _) {
          if (box.isEmpty) {
            return Center(
              child: ElevatedButton(
                onPressed: () async {
                  await DemoDataSeeder.seedDemoStories();
                },
                child: const Text('Load Demo Stories'),
              ),
            );
          }

          final stories = box.values.toList();
          return ListView.builder(
            itemCount: stories.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final story = stories[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  title: Text(
                    story.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text("Project: ${story.projectName}"),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: story.tags
                            .map((t) => Chip(
                                  label: Text(t,
                                      style: const TextStyle(fontSize: 10)),
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DemoStoryDetailScreen(story: story),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _seedAccounts() async {
    await DemoDataSeeder.seedDemoAccounts();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Demo Accounts Loaded! You can now login.')),
      );
    }
  }

  Future<void> _exportDoc() async {
    final box = Hive.box<DemoStoryModel>('demoStoriesBox');
    if (box.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No stories to export.')),
      );
      return;
    }

    try {
      final path =
          await DocExportService().exportStoriesToDoc(box.values.toList());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to: $path')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
