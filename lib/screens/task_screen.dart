import 'package:flutter/material.dart';

import '../models/Task.dart';
import '../services/task_service.dart';
import '../theme/app_theme.dart';
import '../widgets/task_card.dart';
import '../widgets/today_date.dart';
import '../widgets/add_task_form.dart';

class TaskScreen extends StatefulWidget {
  final TaskService taskService;

  const TaskScreen({super.key, required this.taskService});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final List<String> pinnedTaskIds = [];

  void onDeleteTask(String taskId) {
    setState(() {
      widget.taskService.deleteTask(taskId);
      pinnedTaskIds.remove(taskId);
    });
  }

  void onPinTask(String taskId) {
    setState(() {
      if (pinnedTaskIds.contains(taskId)) {
        pinnedTaskIds.remove(taskId);
      } else {
        pinnedTaskIds.add(taskId);
      }
    });
  }

  Future<void> onAddTask() async {
    final newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskForm()),
    );
    if (!mounted) return;

    if (newTask != null) {
      setState(() {
        widget.taskService.tasks.add(newTask);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Task> tasks = widget.taskService.tasks;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.titleColor,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.task_alt,
                    color: AppTheme.titleColor,
                    size: 28,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),
            const TodayDate(),
            const SizedBox(height: 24),

            // add button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onAddTask,
                style: TextButton.styleFrom(
                  backgroundColor: AppTheme.buttonColor,
                  padding: const EdgeInsets.all(18),
                ),
                child: const Text(
                  '+ Add task',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.titleColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // task card
            if (tasks.isEmpty)
              const TaskCard()
            else
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    for (Task task in tasks)
                      TaskCard(
                        task: task,
                        isPinned: pinnedTaskIds.contains(task.id),
                        onDelete: () => onDeleteTask(task.id),
                        onPin: () => onPinTask(task.id),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
