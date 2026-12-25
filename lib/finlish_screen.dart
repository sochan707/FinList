import 'package:finlist/widgets/BottomNavbar.dart';
import 'package:flutter/material.dart';

import 'screens/task-screens/task_screen.dart';
import 'screens/dateline/deadline_screen.dart';
import 'screens/note-pages/note_screen.dart';
import 'services/task_service.dart';

class FinlishScreen extends StatefulWidget {
  const FinlishScreen({super.key});

  @override
  State<FinlishScreen> createState() => _FinlishScreenState();
}

class _FinlishScreenState extends State<FinlishScreen> {
  int selectedIndex = 0;
  // Both screens receive this same task list.
  final TaskService taskService = TaskService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: [
            TaskScreen(taskService: taskService),
            const NoteScreen(),
            DeadlineScreen(taskService: taskService),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: selectedIndex,
        onTabSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}
