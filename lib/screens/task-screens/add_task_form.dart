import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../models/Task.dart';
import '../../widgets/subtask_card.dart';
import '../../widgets/task_dateline.dart';

class AddTaskForm extends StatefulWidget {
  const AddTaskForm({super.key});

  @override
  State<AddTaskForm> createState() => _AddTaskFormState();
}

class _AddTaskFormState extends State<AddTaskForm> {
  final _titleController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  Status _selectedStatus = Status.TODO;
  DateTime? _selectedDeadline;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      Task(
        title: _titleController.text.trim(),
        status: _selectedStatus,
        deadline: _selectedDeadline,
      ),
    );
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
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.titleColor,
                    ),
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
                  padding: const EdgeInsets.only(
                    left: 8,
                    right: 4,
                    top: 4,
                    bottom: 4,
                  ),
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
                    items: const [
                      DropdownMenuItem(
                        value: Status.TODO,
                        child: Text('TO DO'),
                      ),
                      DropdownMenuItem(
                        value: Status.PROGRESS,
                        child: Text('PROGRESS'),
                      ),
                      DropdownMenuItem(value: Status.DONE, child: Text('DONE')),
                    ],
                    onChanged: (newStatus) {
                      if (newStatus != null) {
                        setState(() => _selectedStatus = newStatus);
                      }
                    },
                  ),
                ),
// ========================================= Dateline seleced ===================================================
                TaskDateline(
                  onDateSelected: (date) =>
                      setState(() => _selectedDeadline = date),
                  selectedDate: _selectedDeadline,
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
                IconButton(
                  onPressed: () {
                    // TODO: Implement subtask creation.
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
            const SizedBox(height: 12),
            const SubtaskCard(),
          ],
        ),
      ),
    );
  }
}
