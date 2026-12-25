import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NoteWidget extends StatelessWidget {
  final String title;
  final DateTime lastUpdateAt;
  final String content;
  final VoidCallback? onTap;

  static const List<String> _months = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"];

  const NoteWidget({
    super.key,
    required this.title,
    required this.lastUpdateAt,
    required this.content,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      splashColor: Colors.grey,
      highlightColor: Colors.blueGrey,

      child: Ink(
        width: 220,
        height: 220,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppTheme.taskCardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              '${lastUpdateAt.day}, ${_months[lastUpdateAt.month - 1]}',
              style: const TextStyle(
                color: AppTheme.textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.titleColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.textColor, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}