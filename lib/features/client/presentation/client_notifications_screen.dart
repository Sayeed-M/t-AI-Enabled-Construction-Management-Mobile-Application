import 'package:flutter/material.dart';

class ClientNotificationsScreen extends StatelessWidget {
  const ClientNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample notifications - in a real app, these would come from a database
    final notifications = [
      _NotificationItem(
        title: 'Project Update',
        message: 'Your project milestone has been completed',
        time: DateTime.now().subtract(const Duration(hours: 2)),
        type: _NotificationType.update,
        isRead: false,
      ),
      _NotificationItem(
        title: 'Payment Request',
        message: 'Invoice #1234 is ready for payment',
        time: DateTime.now().subtract(const Duration(days: 1)),
        type: _NotificationType.payment,
        isRead: false,
      ),
      _NotificationItem(
        title: 'Document Uploaded',
        message: 'New construction document has been uploaded',
        time: DateTime.now().subtract(const Duration(days: 2)),
        type: _NotificationType.document,
        isRead: true,
      ),
      _NotificationItem(
        title: 'Schedule Change',
        message: 'Project schedule has been updated',
        time: DateTime.now().subtract(const Duration(days: 3)),
        type: _NotificationType.schedule,
        isRead: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('All notifications marked as read')),
              );
            },
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No Notifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'You\'re all caught up!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _buildNotificationTile(context, notification);
              },
            ),
    );
  }

  Widget _buildNotificationTile(
      BuildContext context, _NotificationItem notification) {
    final icon = _getIconForType(notification.type);
    final color = _getColorForType(notification.type);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: notification.isRead ? null : Colors.blue.shade50,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight:
                notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notification.message),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification.time),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () {
          // Mark as read and show details
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opened: ${notification.title}')),
          );
        },
      ),
    );
  }

  IconData _getIconForType(_NotificationType type) {
    switch (type) {
      case _NotificationType.update:
        return Icons.update;
      case _NotificationType.payment:
        return Icons.payment;
      case _NotificationType.document:
        return Icons.description;
      case _NotificationType.schedule:
        return Icons.calendar_today;
    }
  }

  Color _getColorForType(_NotificationType type) {
    switch (type) {
      case _NotificationType.update:
        return Colors.blue;
      case _NotificationType.payment:
        return Colors.green;
      case _NotificationType.document:
        return Colors.orange;
      case _NotificationType.schedule:
        return Colors.purple;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}

enum _NotificationType {
  update,
  payment,
  document,
  schedule,
}

class _NotificationItem {
  final String title;
  final String message;
  final DateTime time;
  final _NotificationType type;
  final bool isRead;

  _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.isRead,
  });
}
