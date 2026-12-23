import '../models/Note.dart';

class NoteService {
  final List<Note> notes = [];

  Note? getNote(String noteId) {
    for (final note in notes) {
      if (note.id == noteId) {
        return note;
      }
    }

    return null;
  }

  void addNote({String? title, String content = ''}) {
    String? noteTitle = title?.trim();

    if (noteTitle == '') {
      noteTitle = null;
    }

    if (noteTitle != null || content.trim().isNotEmpty) {
      Note note = Note(title: noteTitle, content: content);
      notes.add(note);
    } else {
      throw Exception("Note title cannot be empty");
    }
  }

  void editNote({required String noteId, String? title, String? content}) {
    Note? note = getNote(noteId);

    if (note == null) {
      throw Exception('Note not found');
    }

    note.title = title ?? note.title;
    note.content = content ?? note.content;
    note.lastUpdateAt = DateTime.now();
  }

  void deleteNote(String noteId) {
    Note? note = getNote(noteId);

    if (note == null) {
      throw Exception('Note not found');
    }

    notes.remove(note);
  }

  List<Note> searchNotes(String findNote) {
    String searchText = findNote.trim().toLowerCase();
    List<Note> matches = [];

    if (searchText.isEmpty) {
      return notes.toList();
    }

    for (Note note in notes) {
      String title = note.title?.toLowerCase() ?? '';
      String content = note.content.toLowerCase();

      if (title.contains(searchText) || content.contains(searchText)) {
        matches.add(note);
      }
    }
    return matches;
  }
}
