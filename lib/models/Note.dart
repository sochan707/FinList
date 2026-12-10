import 'package:uuid/uuid.dart';

const Uuid uuid = Uuid();

class Note {
  final String id;
  String? title;
  String content;
  final DateTime createAt;
  DateTime lastUpdateAt;

  Note({this.title, this.content = ""}) : createAt = DateTime.now(), lastUpdateAt = DateTime.now(),  id = uuid.v4();
}
