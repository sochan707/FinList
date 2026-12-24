import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'week_screen.dart';

class DeadlineScreen extends StatefulWidget {
  const DeadlineScreen({super.key});

  @override
  State<DeadlineScreen> createState() => _DeadlineScreenState();
}

class _DeadlineScreenState extends State<DeadlineScreen> {
  bool isWeek = true;

  void selectWeek() {
    setState(() {
      isWeek = true;
    });
  }

  void selectMonth() {
    setState(() {
      isWeek = false;
    });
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
            // Title
            const Text(
              'Deadline',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.titleColor,
              ),
            ),

            const SizedBox(height: 16),

            // Week | Month toggle bar
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: selectWeek,
                      style: TextButton.styleFrom(
                        backgroundColor:
                            isWeek ? AppTheme.buttonColor : Colors.transparent,
                        padding: const EdgeInsets.only(top: 18, bottom: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        overlayColor: Colors.transparent,
                      ),
                      child: const Text(
                        'Week',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.titleColor,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: selectMonth,
                      style: TextButton.styleFrom(
                        backgroundColor:
                            !isWeek ? AppTheme.buttonColor : Colors.transparent,
                        padding: const EdgeInsets.only(top: 18, bottom: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        overlayColor: Colors.transparent,
                      ),
                      child: const Text(
                        'Month',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.titleColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Week view or empty Month placeholder
            if (isWeek)
              const Expanded(child: WeekScreen())
            else
              const Expanded(child: SizedBox()), // TODO: connect MonthPage later
          ],
        ),
      ),
    );
  }
}
