import 'package:flutter/material.dart';

class RoleBadge extends StatelessWidget {
  final String role;
  final bool isLarge;

  const RoleBadge({
    super.key,
    required this.role,
    this.isLarge = false,
  });

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'engineer':
        return Colors.blue;
      case 'worker':
        return Colors.green;
      case 'client':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getRoleColor(role);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 16 : 8,
        vertical: isLarge ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(isLarge ? 12 : 8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: isLarge ? 14 : 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
