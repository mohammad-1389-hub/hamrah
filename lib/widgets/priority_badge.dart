import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/task.dart';

/// برچسب رنگی اولویت کار.
class PriorityBadge extends StatelessWidget {
  final int priority;

  const PriorityBadge({super.key, required this.priority});

  static Color colorOf(int priority) {
    switch (priority) {
      case Task.priorityHigh:
        return AppColors.danger;
      case Task.priorityLow:
        return AppColors.success;
      default:
        return AppColors.warning;
    }
  }

  static String labelOf(int priority) {
    switch (priority) {
      case Task.priorityHigh:
        return 'اولویت زیاد';
      case Task.priorityLow:
        return 'اولویت کم';
      default:
        return 'اولویت متوسط';
    }
  }

  static String shortLabelOf(int priority) {
    switch (priority) {
      case Task.priorityHigh:
        return 'زیاد';
      case Task.priorityLow:
        return 'کم';
      default:
        return 'متوسط';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorOf(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            labelOf(priority),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
