import 'package:finlist/screens/task-screens/subtask_form.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../models/Task.dart';
import '../../widgets/subtask_card.dart';
import '../../widgets/task_dateline.dart';
import '../../services/subtask_service.dart';

enum FormStates { CREATE, EDIT }

class TaskDetailForm extends StatefulWidget {
  final Task? task;
  final bool reviewOnly;

  const TaskDetailForm({super.key, this.task, this.reviewOnly = false})
    : assert(!reviewOnly || task != null);

  @override
  State<TaskDetailForm> createState() => _TaskDetailFormState();
}

class _TaskDetailFormState extends State<TaskDetailForm> {
  final _subtaskService = SubtaskService();

  final _titleController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  Status _selectedStatus = Status.TODO;
  DateTime? _selectedDeadline;
  late final Task _draftTask;

  FormStates get formState =>
      widget.task == null ? FormStates.CREATE : FormStates.EDIT;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _saveTask() {
    final task = widget.task ?? _draftTask;

    if (!widget.reviewOnly) {
      if (!(_formKey.currentState!.validate())) return;

      task.title = _titleController.text.trim();
      task.deadline = _selectedDeadline;
      task.subtasks = _draftTask.subtasks;
    }

    task.status = _selectedStatus;

    Navigator.pop(context, task);
  }

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _draftTask = task == null ? Task(title: '') : Task.copy(task);

    if (task != null) {
      _titleController.text = task.title;
      _selectedStatus = task.status;
      _selectedDeadline = task.deadline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    size: 16,
                    color: AppTheme.textColor,
                  ),
                  label: const Text(
                    'Task',
                    style: TextStyle(fontSize: 24, color: AppTheme.textColor),
                  ),
                  style: TextButton.styleFrom(overlayColor: Colors.transparent),
                ),
                TextButton(
                  onPressed: _saveTask,
                  style: TextButton.styleFrom(overlayColor: Colors.transparent),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontSize: 18, color: AppTheme.titleColor),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ========================================= Form ===================================================
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _titleController,
                readOnly: widget.reviewOnly,
                onFieldSubmitted: (_) => _saveTask(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title';
                  }
                  return null;
                },
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w200,
                  color: AppTheme.titleColor,
                ),
                decoration: const InputDecoration(
                  hintText: 'Enter task',
                  hintStyle: TextStyle(color: AppTheme.titleColor),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.textColor),
                  ),

                  // ========================================= Dropdown ===================================================
                  child: DropdownButton<Status>(
                    value: _selectedStatus,
                    underline: const SizedBox(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.titleColor,
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: Status.TODO,
                        child: Text('TO DO'),
                      ),
                      const DropdownMenuItem(
                        value: Status.PROGRESS,
                        child: Text('PROGRESS'),
                      ),
                      if (formState == FormStates.EDIT)
                        const DropdownMenuItem(
                          value: Status.DONE,
                          child: Text('DONE'),
                        ),
                    ],
                    onChanged: (newStatus) {
                      if (newStatus != null) {
                        setState(() => _selectedStatus = newStatus);
                      }
                    },
                  ),
                ),
                // ========================================= Dateline seleced ===================================================
                AbsorbPointer(
                  absorbing: widget.reviewOnly,
                  child: TaskDateline(
                    onDateSelected: (date) =>
                        setState(() => _selectedDeadline = date),
                    selectedDate: _selectedDeadline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtask',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.titleColor,
                  ),
                ),
                // ================================================ showModelBottomSheet =====================================
                if (!widget.reviewOnly)
                  IconButton(
                    onPressed: () async {
                      await showModalBottomSheet(
                        isScrollControlled: true,
                        context: context,
                        builder: (BuildContext context) {
                          return SubtaskForm(task: _draftTask);
                        },
                      );

                      if (!mounted) return;
                      setState(() {});
                    },
                    icon: const Icon(
                      Icons.add,
                      color: AppTheme.titleColor,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppTheme.textColor),
                      ),
                    ),
                  ),
              ],
            ),
            // ========================================== Display Subtask =========================================
            const SizedBox(height: 12),
            SizedBox(
              height: 300,
              child: _draftTask.subtasks.isEmpty
                  ? const SubtaskCard()
                  : ListView.builder(
                      itemCount: _draftTask.subtasks.length,
                      itemBuilder: (context, index) {
                        final subtask = _draftTask.subtasks[index];

                        if (widget.reviewOnly) {
                          return SubtaskCard(
                            key: ValueKey(subtask.id),
                            subtask: subtask,
                          );
                        }

                        return SubtaskCard(
                          key: ValueKey(subtask.id),
                          subtask: subtask,
                          onToggle: () {
                            setState(() {
                              _subtaskService.editSubtask(
                                task: _draftTask,
                                subtaskId: subtask.id,
                                isCompleted: !(subtask.isCompleted),
                              );
                            });
                          },
                          onDelete: () {
                            setState(() {
                              _subtaskService.deleteSubtask(
                                task: _draftTask,
                                subtaskId: subtask.id,
                              );
                            });
                          },
                          onEdit: () async {
                            await showModalBottomSheet<void>(
                              isScrollControlled: true,
                              context: context,
                              builder: (_) => SubtaskForm(
                                task: _draftTask,
                                subtask: subtask,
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
    );
  }
}
