import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../screens/task_screen.dart';
import '../screens/deadline_screen.dart';
import '../screens/note-pages/note_screen.dart';
import '../screens/pet_screen.dart';

enum NavButtons {
  TASK(icon: Icons.home, pageName: "Home", destinations: TaskScreen()),
  NOTE(icon: Icons.note, pageName: "Note", destinations: NoteScreen()),
  PET(icon: Icons.pets, pageName: "Pet", destinations: PetScreen()),
  DEADLINE(icon: Icons.calendar_month, pageName: "Deadline", destinations: DeadlineScreen());

  final IconData icon;
  final String pageName;
  final Widget destinations;

  const NavButtons({required this.icon, required this.pageName, required this.destinations});
}

class BottomNavBar extends StatefulWidget {
  final ValueChanged<int>? onTabSelected;

  const BottomNavBar({super.key, this.onTabSelected});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {

    return NavigationBar(
        destinations: [
          for(int i = 0; i < NavButtons.values.length; i++)
            NavigationDestination(
              icon: Icon(NavButtons.values[i].icon), 
              label: NavButtons.values[i].pageName
            ),
        ],
        selectedIndex: selectedIndex,
        onDestinationSelected: (index){
          setState(() {
            selectedIndex = index;
          });

          widget.onTabSelected?.call(index);
        },
        indicatorColor: const Color(0xFFF0F0F0),
      );
  }
}