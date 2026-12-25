import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DeadlineTask extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final void Function(bool?) onChanged;

  const DeadlineTask({
    super.key,
    required this.title,
    required this.isCompleted,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      checkboxShape: const CircleBorder(),
      activeColor: AppTheme.buttonColor,
      checkColor: AppTheme.titleColor,

      title: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          color: AppTheme.titleColor,
          decoration: isCompleted
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),

      value: isCompleted,
      onChanged: onChanged,
    );
  }
}
