import 'package:finlist/screens/task-screens/task_done_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/Task.dart';
import '../../services/task_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/task_card.dart';
import 'task_detail_form.dart';

class TaskScreen extends StatefulWidget {
  final TaskService? taskService;

  const TaskScreen({super.key, this.taskService});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  late final TaskService taskService = widget.taskService ?? TaskService();
  final List<String> pinnedTaskIds = [];

  void onDeleteTask(String taskId) {
    setState(() {
      taskService.deleteTask(taskId);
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
      MaterialPageRoute(
        builder: (_) => const TaskDetailForm(), // CREATE
      ),
    );

    if (!mounted || newTask == null) return;

    setState(() {
      taskService.tasks.add(newTask);
    });
  }

  Future<void> onEditTask(Task task) async {
    final updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailForm(task: task), // EDIT
      ),
    );

    if (!mounted || updatedTask == null) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final activeTasks = taskService.tasks
        .where((task) => task.status != Status.DONE)
        .toList();

    final tasks = <Task>[
      ...activeTasks.where((task) => pinnedTaskIds.contains(task.id)),
      ...activeTasks.where((task) => !pinnedTaskIds.contains(task.id)),
    ];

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
                  onPressed: () async {
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TaskDoneScreen(taskService: taskService),
                      ),
                    );

                    if (!mounted) return;
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.task_alt,
                    color: AppTheme.titleColor,
                    size: 28,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),
            Text(
              DateFormat('EEEE, d MMMM').format(DateTime.now()),
              style: const TextStyle(color: AppTheme.textColor, fontSize: 16),
            ),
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
                  style: TextStyle(fontSize: 16, color: AppTheme.titleColor),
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
                        onTap: () => onEditTask(task),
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
