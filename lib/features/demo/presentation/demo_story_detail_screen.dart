import 'package:flutter/material.dart';
import '../domain/demo_story_model.dart';

class DemoStoryDetailScreen extends StatelessWidget {
  final DemoStoryModel story;

  const DemoStoryDetailScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(story.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Header
            Center(
              child: Text(
                story.projectName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            // Financials Card
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildRow("Total Budget", story.projectBudget),
                    const Divider(),
                    _buildRow("Daily Costs", story.dailyCosts),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Actors
            Text("Actors", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(story.actors.length, (index) {
                return Chip(
                  avatar: CircleAvatar(child: Text(story.roles[index][0])),
                  label: Text("${story.actors[index]} (${story.roles[index]})"),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Full Story
            Text("Story", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                story.storyBody,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ),
            const SizedBox(height: 24),

            // Cost Table
            if (story.costTable != null) ...[
              Text("Cost Breakdown",
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: story.costTable!.entries.map((e) {
                    return ListTile(
                      title: Text(e.key),
                      trailing: Text(e.value,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // AI Insights
            if (story.aiPredictions != null) ...[
              Text("AI Insights",
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                color: Colors.purple.shade50,
                child: ListTile(
                  leading: const Icon(Icons.psychology, color: Colors.purple),
                  title: Text(story.aiPredictions!),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Remarks
            if (story.clientRemarks != null || story.engineerNotes != null) ...[
              Text("Communication Log",
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (story.engineerNotes != null)
                ListTile(
                  leading: const Icon(Icons.engineering),
                  title: const Text("Engineer Notes"),
                  subtitle: Text(story.engineerNotes!),
                ),
              if (story.clientRemarks != null)
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text("Client Remarks"),
                  subtitle: Text(story.clientRemarks!),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
