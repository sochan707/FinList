import 'package:finlist/models/Note.dart';
import 'package:finlist/services/note_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('addNote trims the title and saves the content', () {
    NoteService service = NoteService();

    service.addNote(title: '  Exam tips  ', content: 'Read chapter one');

    final note = service.notes.single;
    expect(note.title, 'Exam tips');
    expect(note.content, 'Read chapter one');
  });

  test('getNote finds a note by its ID', () {
    NoteService service = NoteService();

    service.addNote(title: 'Exam tips');
    service.addNote(title: 'Exam tips');

    final secondNote = service.notes.last;

    expect(service.getNote(secondNote.id), same(secondNote));
    expect(service.getNote('wwwwwwwwww'), isNull);
  });

  test('editNote updates the content and last edited time', () {
    NoteService service = NoteService();

    service.addNote(title: 'Exam tips', content: 'Read chapter one');

    final note = service.notes.single;
    final createdAt = note.createAt;
    final previousUpdate = DateTime(2000);

    note.lastUpdateAt = previousUpdate;

    service.editNote(noteId: note.id, content: 'Read chapter two');

    expect(note.title, 'Exam tips');
    expect(note.content, 'Read chapter two');
    expect(note.createAt, createdAt);
    expect(note.lastUpdateAt.isAfter(previousUpdate), isTrue);
  });

  test('editNote keeps an existing note after both fields are cleared', () {
    NoteService service = NoteService();

    service.addNote(title: 'Exam tips', content: 'Read chapter one');
    final note = service.notes.single;

    service.editNote(noteId: note.id, title: '', content: '');

    expect(service.notes.single, same(note));
    expect(note.title, isEmpty);
    expect(note.content, isEmpty);
  });

  test('deleteNote removes the note with the matching ID', () {
    NoteService service = NoteService();

    service.addNote(title: 'Exam tips');
    service.addNote(title: 'Project ideas');

    final firstNote = service.notes.first;
    final secondNote = service.notes.last;

    service.deleteNote(secondNote.id);

    expect(service.notes.single, same(firstNote));
    expect(service.getNote(secondNote.id), isNull);
  });

  test('editing or deleting a missing note throws an exception', () {
    NoteService service = NoteService();
    const missingId = 'hihihihihi';

    expect(() => service.editNote(noteId: missingId), throwsException);
    expect(() => service.deleteNote(missingId), throwsException);
  });

  test('searchNotes matches part of a title or content regardless of case', () {
    NoteService service = NoteService();

    service.addNote(title: 'Exam tips');
    service.addNote(content: 'Review the exam questions');
    service.addNote(title: 'Project ideas');

    List<Note> matches = service.searchNotes('  EXA  ');

    expect(matches, [service.notes[0], service.notes[1]]);
    expect(service.searchNotes('missing'), isEmpty);
  });
}
