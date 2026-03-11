import 'package:flutter/material.dart';

class AIInsightsWidget extends StatelessWidget {
  const AIInsightsWidget({super.key});

  // Simulated AI insights
  List<Map<String, dynamic>> _getRandomInsights() {
    final insights = [
      {
        'icon': Icons.trending_up,
        'color': Colors.orange,
        'title': 'Material Overuse Alert',
        'message': 'Steel usage is 12% higher than planned for this week.',
      },
      {
        'icon': Icons.cloud,
        'color': Colors.blue,
        'title': 'Weather Impact',
        'message': 'Rain expected tomorrow. Excavation speed may drop by 30%.',
      },
      {
        'icon': Icons.warning_amber,
        'color': Colors.red,
        'title': 'Delay Risk',
        'message': 'Projected 3-day delay if current pace continues.',
      },
      {
        'icon': Icons.star,
        'color': Colors.green,
        'title': 'Top Performer',
        'message': 'Worker Azeem has 140 performance points this month.',
      },
      {
        'icon': Icons.speed,
        'color': Colors.purple,
        'title': 'Productivity Boost',
        'message': 'Team efficiency increased by 8% this week.',
      },
    ];

    // Return 2-3 random insights
    insights.shuffle();
    return insights.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final insights = _getRandomInsights();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.psychology, color: Colors.deepPurple),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI Insights',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...insights.map((insight) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(insight['icon'] as IconData,
                          color: insight['color'] as Color, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              insight['title'] as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            Text(
                              insight['message'] as String,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
