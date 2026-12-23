import 'package:flutter/material.dart';

class NoteWidget extends StatelessWidget {
  String title;
  DateTime lastUpdateAt;
  String content;
  int maxCharacter = 25;

  NoteWidget({super.key, required this.title, required this.lastUpdateAt, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(

      ),
      child: Column(
        children: [
          Text(lastUpdateAt.timeZoneName),
          Text(title),
          Text(content.length > maxCharacter ? "${content.substring(0,maxCharacter)}..." : content)
        ],
      ),
    );
  }
}