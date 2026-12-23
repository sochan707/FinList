import 'package:flutter/material.dart';

class NoteWidget extends StatelessWidget {
  final String title;
  final DateTime lastUpdateAt;
  final String content;

  static const List<String> _months = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"];

  const NoteWidget({
    super.key,
    required this.title,
    required this.lastUpdateAt,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {},
      splashColor: Colors.grey,
      highlightColor: Colors.blueGrey,

      child: Ink(
        width: 220,
        height: 220,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              '${lastUpdateAt.day}, ${_months[lastUpdateAt.month - 1]}',
              style: const TextStyle(
                color: Color(0xFF9F99A1),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF403645),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF756D78), fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
