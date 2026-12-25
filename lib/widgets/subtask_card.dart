import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';
import '../models/Subtask.dart';

class SubtaskCard extends StatelessWidget {
  final Subtask? subtask;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const SubtaskCard({
    super.key,
    this.subtask,
    this.onToggle,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final item = subtask;

    if (item == null) {
      return Container(
        width: double.infinity,
        height: 80,
        decoration: BoxDecoration(
          color: AppTheme.taskCardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const Text(
          'No subtask yet',
          style: TextStyle(fontSize: 14, color: AppTheme.textColor),
        ),
      );
    }
    final deadline = item.deadline;
    final priorityColor = switch (item.priority) {
      Priority.HIGH => Colors.red,
      Priority.MEDIUM => Colors.yellow,
      Priority.LOW => Colors.green,
    };

    return Card(
      elevation: 0,
      color: AppTheme.taskCardColor,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onEdit,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Checkbox(
          value: item.isCompleted,
          onChanged: onToggle == null ? null : (_) => onToggle!(),
          activeColor: AppTheme.titleColor,
        ),
        title: Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, color: AppTheme.titleColor),
        ),
        subtitle: Text(
          deadline == null
              ? 'No deadline'
              : DateFormat('dd/MM/yyyy').format(deadline),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 12, color: priorityColor),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              color: AppTheme.titleColor,
            ),
          ],
        ),
      ),
    );
  }
}
