import 'package:finlist/widgets/task_dateline.dart';
import 'package:finlist/theme/app_theme.dart';
import 'package:flutter/material.dart';

enum Priorties { High, Medium, Low }

class SubtaskForm extends StatefulWidget {
  const SubtaskForm({super.key});

  @override
  State<SubtaskForm> createState() => _SubtaskFormState();
}

class _SubtaskFormState extends State<SubtaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  DateTime? _selectedDeadline;
  Priorties _selectedPriority = Priorties.Medium;
  
// ===================================== Function ======================================
  void _saveSubtask(){
    if(!(_formKey.currentState!.validate())) return;

    final title = _titleController.text.trim();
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
        border: Border.fromBorderSide(
          BorderSide(color: Color(0xFF0796F3), width: 2),
        ),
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
                tooltip: 'Delete subtask',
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
                  child: DropdownButton<Priorties>(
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
                    items: Priorties.values.map((item) {
                      return DropdownMenuItem<Priorties>(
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
            ],
          ),
        ],
      ),
    );
  }
}
