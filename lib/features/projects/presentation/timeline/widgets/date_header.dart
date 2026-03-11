import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateHeader extends StatelessWidget {
  final DateTime minDate;
  final DateTime maxDate;
  final double dayWidth;

  const DateHeader({
    super.key,
    required this.minDate,
    required this.maxDate,
    required this.dayWidth,
  });

  @override
  Widget build(BuildContext context) {
    final totalDays = maxDate.difference(minDate).inDays + 1;
    
    return Container(
      height: 50,
      color: Colors.grey[200],
      child: Stack(
        children: List.generate(totalDays, (index) {
          final date = minDate.add(Duration(days: index));
          // Show Week Labels or Month Labels depending on zoom? 
          // For simplicity, showing every day tick, but labelling sporadically
          
          bool showLabel = false;
          // Simple logic: Label every Monday, or every 1st of month depending on width
          if (dayWidth > 40) {
            showLabel = true; // Show all
          } else if (dayWidth > 15) {
             // Show every few days
             showLabel = index % 3 == 0;
          } else {
             // Show every week
             showLabel = date.weekday == DateTime.monday;
          }

          return Positioned(
            left: index * dayWidth,
            width: dayWidth,
            bottom: 0,
            top: 0,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: Colors.grey.shade300)),
              ),
              child: showLabel
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('d').format(date),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Text(
                          DateFormat('MMM').format(date),
                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    )
                  : null,
            ),
          );
        }),
      ),
    );
  }
}
