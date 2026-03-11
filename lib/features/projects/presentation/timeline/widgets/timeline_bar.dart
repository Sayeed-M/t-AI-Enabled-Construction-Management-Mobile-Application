import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimelineBar extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final DateTime minDate;
  final double dayWidth;
  final double progress;
  final Color color;

  const TimelineBar({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.minDate,
    required this.dayWidth,
    required this.progress,
    this.color = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    final startOffset = startDate.difference(minDate).inDays * dayWidth;
    final durationDays = endDate.difference(startDate).inDays;
    final width = (durationDays + 1) * dayWidth;

    return Container(
      margin: EdgeInsets.only(left: startOffset),
      height: 30,
      width: width,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Stack(
        children: [
          // Progress Fill
          FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          // Tooltip/Dates (Visible on hover or large enough width)
          if (width > 60)
            Center(
              child: Text(
                '${DateFormat('MM/dd').format(startDate)} - ${DateFormat('MM/dd').format(endDate)}',
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black87,
                    fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
