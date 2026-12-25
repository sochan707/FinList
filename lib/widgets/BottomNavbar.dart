import 'package:flutter/material.dart';

enum NavButtons {
  TASK(icon: Icons.home, pageName: 'Home'),
  NOTE(icon: Icons.note, pageName: 'Note'),
  DEADLINE(icon: Icons.calendar_month, pageName: 'Deadline');

  final IconData icon;
  final String pageName;

  const NavButtons({required this.icon, required this.pageName});
}

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onTabSelected,
      indicatorColor: const Color(0xFFF0F0F0),
      destinations: [
        for (NavButtons button in NavButtons.values)
          NavigationDestination(
            icon: Icon(button.icon),
            label: button.pageName,
          ),
      ],
    );
  }
}
