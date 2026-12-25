import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/Subtask.dart';

class SubtaskCard extends StatelessWidget {
  final Subtask? subtask;
  final VoidCallback? onToggle;

  const SubtaskCard({super.key, this.subtask, this.onToggle});

  @override
  Widget build(BuildContext context) {
    if (subtask == null) {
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
    } //

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.taskCardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onToggle,
            icon: Icon(
              subtask!.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked_outlined,
              color: AppTheme.titleColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 20),
          Text(
            subtask!.title,
            style: const TextStyle(fontSize: 15, color: AppTheme.titleColor),
          ),
        ],
      ),
    );
  }
}
