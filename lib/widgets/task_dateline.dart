import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';

class TaskDateline extends StatelessWidget {
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;

  const TaskDateline({
    super.key,
    required this.onDateSelected,
    required this.selectedDate,
  });

  String formatDate(DateTime? date) {
    if (date == null) {
      return 'dd/mm/yyyy';
    }

    return DateFormat('dd/MM/yyyy').format(date);
  }

  Future<void> pickDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          selectedDate ??
          DateTime.now(), // if day pick hightligh selecdate if no show now date
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
    );

    if (picked != null) {
      onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => pickDate(context),
      icon: const Icon(
        Icons.calendar_month_outlined,
        color: AppTheme.titleColor,
        size: 20,
      ),
      label: Text(
        formatDate(selectedDate),
        style: const TextStyle(fontSize: 15, color: AppTheme.titleColor),
      ),
    );
  }
}
