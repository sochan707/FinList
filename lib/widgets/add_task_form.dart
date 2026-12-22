import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/Task.dart';
import '../models/Subtask.dart';
import 'status_dropdown.dart';
import 'subtask_card.dart';
import 'task_dateline.dart';


class AddTaskForm extends StatefulWidget {
  const AddTaskForm({super.key});

  @override
  State<AddTaskForm> createState() => _AddTaskFormState();
  
}
  class _AddTaskFormState extends State<AddTaskForm> {
    final TextEditingController titleController = TextEditingController();
    Status selectedStatus = Status.TODO;
    DateTime? selectedDeadline;
    List<Subtask> subtasks = [];

    final formKey = GlobalKey<FormState>();

  @override
  void dispose(){
    titleController.dispose();
    super.dispose();
  }

  void goBack(){
    if(!formKey.currentState!.validate()){
      return ;
    }

    Task newTask = Task(title: titleController.text.trim(), status: selectedStatus, deadline: selectedDeadline);
    newTask.subtasks = subtasks;
    Navigator.pop(context, newTask);
  }

  void changeStatus(Status newStatus){
    setState(() {
      selectedStatus = newStatus;
    });
  }

  void changeDateline(DateTime pickedDate){
    setState(() {
      selectedDeadline = pickedDate;
    });
  }

  void addSubtask(){

  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Padding(padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.textColor),
                label: const Text('Task', style: TextStyle(fontSize: 24, color: AppTheme.textColor)),
                style: TextButton.styleFrom(overlayColor: Colors.transparent),
              ),
              TextButton(
                onPressed: goBack,
                style: TextButton.styleFrom(overlayColor: Colors.transparent),
                child: const Text('Save', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: AppTheme.titleColor),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 10,),

          Form(
            key: formKey,
            child: TextFormField(
              controller: titleController,
              onFieldSubmitted: (value) => goBack(),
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
          const SizedBox(height: 20,),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusDropdown(value: selectedStatus, onChanged: changeStatus),
              TaskDateline(onDateSelected: changeDateline, selectedDate: selectedDeadline),
            ],
          ),

          const SizedBox(height: 28,),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtask', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.titleColor,),
              ),
              IconButton(onPressed: addSubtask, icon: const Icon(Icons.add, color : AppTheme.titleColor, size: 20),
              style: IconButton.styleFrom( backgroundColor: Colors.grey.shade100, shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8), side: const BorderSide(color: AppTheme.textColor),
                    ),
                  ),
              ),
              
            ],
          ),
          
          const SizedBox(height: 12,),
          if(subtasks.isEmpty)
           const SubtaskCard()
          else
           for (Subtask sub in subtasks) SubtaskCard(subtask: sub,)
          
        ],
      ),
      ),
    );
  }
}