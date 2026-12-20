import 'package:flutter/material.dart'  ;
import '../theme/app_theme.dart';
  

class TodayDate extends StatelessWidget {
  const TodayDate ({super.key});

  String _formatToday(){
    final now = DateTime.now();
    List<String> weekdays = ['monday','tuesday','wednesday','thursday','friday','saturday', 'sunday',];
    List<String> months = ['january', 'february', 'march', 'april', 'may', 'june', 'july', 'august', 'september','october','november','december',];

    String dayName = weekdays[now.weekday -1];
    String monthName = months[now.month -1];
    return '$dayName, ${now.day} $monthName';
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Text(_formatToday(), style: const TextStyle(color: AppTheme.textColor, fontSize: 16),);
  }
}
