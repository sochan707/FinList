import 'package:finlist/widgets/task_dateline.dart';
import 'package:finlist/theme/app_theme.dart';

import '../../models/Subtask.dart';
import '../../models/Task.dart';
import '../../services/subtask_service.dart';

import 'package:flutter/material.dart';

enum Priorities { High, Medium, Low }

class SubtaskForm extends StatefulWidget {
  final Task task;
  final Subtask? subtask;

  const SubtaskForm({super.key, required this.task, this.subtask});

  @override
  State<SubtaskForm> createState() => _SubtaskFormState();
}

class _SubtaskFormState extends State<SubtaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subtaskService = SubtaskService();
  DateTime? _selectedDeadline;
  Priorities _selectedPriority = Priorities.Medium;

  @override
  void initState() {
    super.initState();
    final subtask = widget.subtask;
    if (subtask == null) return;

    _titleController.text = subtask.title;
    _descriptionController.text = subtask.description ?? '';
    _selectedDeadline = subtask.deadline;
    _selectedPriority = switch (subtask.priority) {
      Priority.HIGH => Priorities.High,
      Priority.MEDIUM => Priorities.Medium,
      Priority.LOW => Priorities.Low,
    };
  }

  // ===================================== Function ======================================
  void _saveSubtask() {
    if (!(_formKey.currentState!.validate())) return;

    final priority = switch (_selectedPriority) {
      Priorities.High => Priority.HIGH,
      Priorities.Medium => Priority.MEDIUM,
      Priorities.Low => Priority.LOW,
    };

    final subtask = widget.subtask;
    if (subtask == null) {
      _subtaskService.createSubtask(
        task: widget.task,
        title: _titleController.text,
        description: _descriptionController.text,
        deadline: _selectedDeadline,
        priority: priority,
      );
    } else {
      _subtaskService.editSubtask(
        task: widget.task,
        subtaskId: subtask.id,
        title: _titleController.text,
        description: _descriptionController.text,
        deadline: _selectedDeadline,
        priority: priority,
      );
    }
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ====================================== Build ========================================
  @override
  Widget build(BuildContext context) {
    const controlTextStyle = TextStyle(
      color: AppTheme.titleColor,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );
    final controlBorder = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: Color(0xFF858585), width: 1.3),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============================================= TextFormField + Cancel =========================================
          Row(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _titleController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a subtask title';
                      }
                      return null;
                    },
                    style: const TextStyle(
                      color: AppTheme.titleColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Enter subtask',
                      hintStyle: TextStyle(color: Color(0xFF7D7480)),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
                ),
              ),

              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.clear_rounded),
                iconSize: 30,
                color: const Color(0xFF616161),
              ),
            ],
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFCEC8D0)),
          const SizedBox(height: 22),
          // ================================================= Deadline =============================================
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TaskDateline(
                selectedDate: _selectedDeadline,
                placeholder: 'Dateline',
                textStyle: controlTextStyle,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.titleColor,
                  backgroundColor: const Color(0xFFF1F1F1),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: controlBorder,
                ),
                onDateSelected: (date) {
                  setState(() => _selectedDeadline = date);
                },
              ),

              // =============================================== Priority ==============================================
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: ShapeDecoration(
                  color: const Color(0xFFF1F1F1),
                  shape: controlBorder,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Priorities>(
                    isDense: true,
                    style: controlTextStyle,
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    icon: const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(Icons.keyboard_arrow_down_rounded),
                    ),
                    iconEnabledColor: const Color(0xFF616161),
                    value: _selectedPriority,
                    items: Priorities.values.map((item) {
                      return DropdownMenuItem<Priorities>(
                        value: item,
                        child: Text(item.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedPriority = value);
                    },
                  ),
                ),
              ),
              // ========================================== Decription =======================================
              TextField(
                controller: _descriptionController,
                maxLength: 500,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: 'Enter your description here...',
                  hintStyle: TextStyle(
                    color: const Color.fromARGB(255, 94, 94, 94),
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: AppTheme.taskCardColor,
                  contentPadding: EdgeInsets.all(16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.blue, width: 1.5),
                  ),
                ),
              ),
              // ======================================== Save Button ===================================
              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saveSubtask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.buttonColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Text(
                      widget.subtask == null ? 'Save subtask' : 'Save changes',
                      style: TextStyle(color: AppTheme.titleColor),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
