import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../domain/demo_story_model.dart';

class DocExportService {
  Future<String> exportStoriesToDoc(List<DemoStoryModel> stories) async {
    final StringBuffer buffer = StringBuffer();

    // Title Page
    buffer.writeln("CONSTRUCTOR MAN - DEMO PROJECT STORIES");
    buffer.writeln("Generated on: ${DateTime.now().toLocal()}");
    buffer.writeln("=" * 50);
    buffer.writeln("\n");

    for (var story in stories) {
      buffer.writeln("STORY: ${story.title.toUpperCase()}");
      buffer.writeln("Project: ${story.projectName}");
      buffer.writeln("-" * 30);

      buffer.writeln("\n[ACTORS]");
      for (int i = 0; i < story.actors.length; i++) {
        buffer.writeln("- ${story.actors[i]} (${story.roles[i]})");
      }

      buffer.writeln("\n[FINANCIALS]");
      buffer.writeln("Budget: ${story.projectBudget}");
      buffer.writeln("Daily Costs: ${story.dailyCosts}");

      if (story.costTable != null) {
        buffer.writeln("\n[COST BREAKDOWN]");
        story.costTable!.forEach((k, v) {
          buffer.writeln("$k: $v");
        });
      }

      buffer.writeln("\n[STORY DETAIL]");
      buffer.writeln(story.storyBody);

      if (story.aiPredictions != null) {
        buffer.writeln("\n[AI INSIGHTS]");
        buffer.writeln(story.aiPredictions);
      }

      if (story.clientRemarks != null) {
        buffer.writeln("\n[CLIENT REMARKS]");
        buffer.writeln(story.clientRemarks);
      }

      buffer.writeln("\n${'=' * 50}\n");
    }

    try {
      final directory =
          await getApplicationDocumentsDirectory(); // Internal storage
      final demoDir = Directory('${directory.path}/DemoFiles');
      if (!await demoDir.exists()) {
        await demoDir.create(recursive: true);
      }

      final file = File('${demoDir.path}/demo_project_stories.doc');
      await file.writeAsString(buffer.toString());
      return file.path;
    } catch (e) {
      throw Exception("Failed to export DOC: $e");
    }
  }
}
