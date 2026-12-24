import 'package:flutter/material.dart';

import '../models/Task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatelessWidget {
  final Task? task;
  final bool isPinned;
  final VoidCallback? onDelete;
  final VoidCallback? onPin;
  final VoidCallback? onTap;

  const TaskCard({
    super.key,
    this.task,
    this.isPinned = false,
    this.onPin,
    this.onDelete,
    this.onTap,
  });

  void handleMenu(String value) {
    if (value == 'delete' && onDelete != null) {
      onDelete!();
    }
    if (value == 'pin' && onPin != null) {
      onPin!();
    }
  }

  Color getCardColor() {
    final deadline = task?.deadline;

    if (deadline == null || task?.status == Status.DONE) {
      return AppTheme.taskCardColor;
    }

    final today = DateUtils.dateOnly(DateTime.now());
    final warningDate = DateTime(today.year, today.month, today.day + 3);

    if (deadline.isBefore(today)) {
      return Colors.red.shade400;
    }

    if (!deadline.isAfter(warningDate)) {
      return Colors.yellow.shade100;
    }

    return AppTheme.taskCardColor;
  }

  @override
  Widget build(BuildContext context) {
    if (task == null) {
      return Container(
        width: double.infinity,
        height: 150,
        decoration: BoxDecoration(
          color: AppTheme.taskCardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: const Text(
          'No task',
          style: TextStyle(fontSize: 16, color: AppTheme.textColor),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      highlightColor: Colors.grey,
      splashColor: Colors.white,
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: getCardColor(),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isPinned && task!.status != Status.DONE)
                  const Icon(
                    Icons.push_pin,
                    size: 16,
                    color: AppTheme.titleColor,
                  )
                else
                  const SizedBox(),

                Text(
                  '${task!.subtasks.length} subtasks',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textColor,
                  ),
                ),
              ],
            ),

            // name of task
            Text(
              task!.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.titleColor,
              ),
            ),

            // menu button
            Align(
              alignment: Alignment.bottomRight,
              child: PopupMenuButton<String>(
                color: Colors.grey.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppTheme.textColor),
                ),
                onSelected: handleMenu,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: AppTheme.titleColor,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Delete',
                          style: TextStyle(color: AppTheme.titleColor),
                        ),
                      ],
                    ),
                  ),
                  if (task!.status != Status.DONE)
                    PopupMenuItem(
                      value: 'pin',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.push_pin_outlined,
                            size: 18,
                            color: AppTheme.titleColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isPinned ? 'Unpin' : 'Pin',
                            style: const TextStyle(color: AppTheme.titleColor),
                          ),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.more_horiz,
                    size: 18,
                    color: AppTheme.titleColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
