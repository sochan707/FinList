import 'package:finlist/widgets/BottomNavbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class FinlishScreen extends StatefulWidget {
  const FinlishScreen({super.key});

  @override
  State<FinlishScreen> createState() => _FinlishScreenState();
}

class _FinlishScreenState extends State<FinlishScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NavButtons.values[selectedIndex].destinations,
      bottomNavigationBar: BottomNavBar(
        onTabSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}