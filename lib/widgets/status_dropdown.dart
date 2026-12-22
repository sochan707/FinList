import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/Task.dart';

class StatusDropdown extends StatelessWidget{
  final Status value;
  final Function(Status) onChanged;

  const StatusDropdown({super.key, required this.value, required this.onChanged});

  String getText(Status status){
    switch (status){
      case Status.TODO: return 'TO DO';
      case Status.PROGRESS : return 'PROGRESS';
      case Status.DONE : return 'DONE';
    }
  }
  @override
  Widget build(BuildContext context) {
    
    return Container(
      padding: const EdgeInsets.only(left: 8, right: 4, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.textColor),
      ),

      child: DropdownButton<Status>(
        value: value, 
        underline: const SizedBox(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.titleColor,
        ),
        items: [
          for(Status status in Status.values)
          DropdownMenuItem(
            value: status,
            child: Text(getText(status)),
          ),
        ],
        onChanged: (newValue){
          if (newValue != null){
            onChanged(newValue);
          }
        }
      ),
    );
  }

}