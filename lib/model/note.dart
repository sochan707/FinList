class Note {
  final String id;
  final String? title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    this.title,
    this.body = '',
    required this.createdAt,
    required this.updatedAt,
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError('Note ID cannot be empty');
    }
  }
}