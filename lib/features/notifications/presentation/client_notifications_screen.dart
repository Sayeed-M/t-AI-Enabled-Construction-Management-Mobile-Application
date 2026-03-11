import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../projects/domain/project_model.dart';
import '../../auth/domain/user_model.dart';

class ClientNotificationsScreen extends ConsumerStatefulWidget {
  const ClientNotificationsScreen({super.key});

  @override
  ConsumerState<ClientNotificationsScreen> createState() =>
      _ClientNotificationsScreenState();
}

class _ClientNotificationsScreenState
    extends ConsumerState<ClientNotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    // Get projects and generate notifications
    final projectsBox = Hive.box<ProjectModel>('projectsBox');
    final userBox = Hive.box<UserModel>('usersBox');

    final clientUser = userBox.values.firstWhere(
      (u) => u.role.toLowerCase() == 'client',
      orElse: () => UserModel(
        id: 0,
        name: 'Client',
        role: 'Client',
        password: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    final projects = projectsBox.values
        .where((p) => p.clientId == clientUser.id || p.clientId == null)
        .toList();

    // Generate mock notifications based on projects
    final notifications = <Map<String, dynamic>>[];

    for (final project in projects) {
      // Milestone notifications
      for (final milestone in project.milestones) {
        if (milestone.status.toLowerCase() == 'pending') {
          notifications.add({
            'id': '${project.id}_${milestone.id}_pending',
            'type': 'milestone_approval',
            'title': 'Milestone Approval Required',
            'message':
                '${milestone.title} for ${project.title} is awaiting your approval',
            'project': project.title,
            'date': DateTime.now().subtract(const Duration(hours: 2)),
            'read': false,
            'icon': Icons.thumb_up,
            'color': Colors.orange,
          });
        }
      }

      // Project update notifications
      notifications.add({
        'id': '${project.id}_update',
        'type': 'project_update',
        'title': 'Project Progress Update',
        'message':
            '${project.title} is ${(project.progress * 100).toInt()}% complete',
        'project': project.title,
        'date': DateTime.now().subtract(const Duration(days: 1)),
        'read': false,
        'icon': Icons.trending_up,
        'color': Colors.blue,
      });
    }

    // Add some general notifications
    notifications.add({
      'id': 'welcome',
      'type': 'system',
      'title': 'Welcome to BuilderPop',
      'message':
          'Track your construction projects and approve milestones easily',
      'project': null,
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'read': true,
      'icon': Icons.info,
      'color': Colors.grey,
    });

    // Sort by date, newest first
    notifications.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

    setState(() {
      _notifications.clear();
      _notifications.addAll(notifications);
    });
  }

  void _markAsRead(int index) {
    setState(() {
      _notifications[index]['read'] = true;
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification['read'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => n['read'] == false).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              onPressed: _markAllAsRead,
              icon: const Icon(Icons.done_all, color: Colors.white),
              label: const Text(
                'Mark all read',
                style: TextStyle(color: Colors.white),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                if (unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.blue.shade50,
                    child: Row(
                      children: [
                        Icon(Icons.notifications_active,
                            color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'You have $unreadCount unread notification${unreadCount > 1 ? 's' : ''}',
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      return _buildNotificationCard(notification, index);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification, int index) {
    final isRead = notification['read'] as bool;

    return Dismissible(
      key: Key(notification['id'] as String),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        setState(() {
          _notifications.removeAt(index);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification deleted')),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        elevation: isRead ? 0 : 2,
        color: isRead ? Colors.grey.shade50 : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isRead ? Colors.transparent : Colors.blue.shade100,
            width: 1,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (notification['color'] as Color).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              notification['icon'] as IconData,
              color: notification['color'] as Color,
              size: 28,
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  notification['title'] as String,
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              if (!isRead)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                notification['message'] as String,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (notification['project'] != null) ...[
                    Icon(Icons.business, size: 12, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      notification['project'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                    Text(' • ', style: TextStyle(color: Colors.grey[500])),
                  ],
                  Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(notification['date'] as DateTime),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
          onTap: () {
            if (!isRead) {
              _markAsRead(index);
            }
            _handleNotificationTap(notification);
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _handleNotificationTap(Map<String, dynamic> notification) {
    final type = notification['type'] as String;

    switch (type) {
      case 'milestone_approval':
        Navigator.pushNamed(context, '/clientApprovals');
        break;
      case 'project_update':
        Navigator.pushNamed(context, '/clientProgress');
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening ${notification['title']}')),
        );
    }
  }
}
