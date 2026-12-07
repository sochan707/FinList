import 'dateOnly.dart';

class Memo {
  final DateOnly date;
  final String text;

  Memo({
    required this.date,
    this.text = '',
  });
}