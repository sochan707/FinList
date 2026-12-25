import 'package:finlist/models/Task.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/task_card.dart';
import '../../services/task_service.dart';
import 'task_detail_form.dart';

class TaskDoneScreen extends StatefulWidget {
  final TaskService taskService;

  const TaskDoneScreen({super.key, required this.taskService});

  @override
  State<TaskDoneScreen> createState() => _TaskDoneScreenState();
}

class _TaskDoneScreenState extends State<TaskDoneScreen> {
  void onDeleteTask(String taskId) {
    setState(() {
      widget.taskService.deleteTask(taskId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.taskService.tasks
        .where((task) => task.status == Status.DONE)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios, size: 16),
                label: const Text('Task'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.textColor,
                  textStyle: const TextStyle(fontSize: 24),
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                  alignment: Alignment.centerLeft,
                ),
              ),

              const SizedBox(height: 24),

              // Page title
              const Text(
                'Completed tasks',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.titleColor,
                ),
              ),

              const SizedBox(height: 24),

              // Task grid
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: tasks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    final task = tasks[index];

                    return TaskCard(
                      task: task,
                      onDelete: () => onDeleteTask(task.id),
                      onTap: () async {
                        await Navigator.push<Task>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                TaskDetailForm(task: task, reviewOnly: true),
                          ),
                        );

                        if (!mounted) return;
                        setState(() {});
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
