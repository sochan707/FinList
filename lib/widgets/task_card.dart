import 'package:flutter/material.dart';
import '../models/Task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatelessWidget {
  final Task? task;

  const TaskCard({super.key, this.task,});

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    if(task == null){
      return Container(
        width: double.infinity, height: 150,
        decoration: BoxDecoration(
          color: AppTheme.taskCardColor, borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: const Text('No task', style: TextStyle(fontSize: 16, color: AppTheme.textColor),),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.taskCardColor, borderRadius: BorderRadius.circular(16),),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // subtask on the right
          Align(alignment: Alignment.topRight,
          child: Text('${task!.subtasks.length} subtasks', style: const TextStyle(fontSize: 10, color: AppTheme.textColor),), 
          ),

          // name of task 
          Text(
            task!.title, 
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.titleColor,),
          ),

          // menu button 
          Align(
            alignment: Alignment.bottomRight,
            child: IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz, size: 18, color: AppTheme.titleColor,),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              minimumSize: const Size(28, 28),
              padding: EdgeInsets.zero,
            ),
            ),
          ),
        ],
      ),
    );
  }




  
}