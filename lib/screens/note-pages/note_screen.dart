import 'package:flutter/material.dart';

import '../../services/note_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/NoteWidget.dart';
import '../../models/Note.dart';
import 'note_add_screen.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  NoteService noteService = NoteService();

  void onDeleteNote(String noteId) {
    setState(() {
      noteService.deleteNote(noteId);
    });
  }

  Future<void> onAddNote() async{
    final newNote = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const NoteAddScreen()),
      );

    if(newNote != null){
      setState(() {
        noteService.addNote(title: newNote.title, content: newNote.content);
      });
    }
  }

  Future<void> onEditNote(Note note) async {
  final updatedNote = await Navigator.push<Note>(
    context,
    MaterialPageRoute(
      builder: (context) => NoteAddScreen(existingNote: note),
    ),
  );

  if (updatedNote != null) {
    setState(() {
      noteService.editNote(noteId: note.id,title: updatedNote.title,content: updatedNote.content,);
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
// =================================================== Page Title ===================================================
            const Text(
              "Notes",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.titleColor),
            ),

// =================================================== Search Bar ===================================================
            Autocomplete<String>(
              optionsBuilder: (value) {
                final query = value.text.trim().toLowerCase();

                if (query.isEmpty) {
                  return [];
                }

                return noteService.notes
                    .map((note) => note.title ?? '')
                    .where((title) => title.toLowerCase().contains(query));
              },
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onSubmitted: (_) => onSubmitted(),
                  decoration: const InputDecoration(
                    hintText: "Search notes...",
                    prefixIcon: Icon(Icons.search),
                    contentPadding: EdgeInsets.all(24),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(24)),
                    ),
                  ),
                );
              },
            ),

// =================================================== Body ===================================================
            if (noteService.notes.isEmpty)
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(color: AppTheme.taskCardColor, borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Text("No Note yet", style: TextStyle(fontSize: 16, color: AppTheme.textColor),),
            )
            else
              Expanded(
                child: GridView.builder(
                  itemCount: noteService.notes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final note = noteService.notes[index];
                    return NoteWidget(
                      title: note.title ?? '',
                      lastUpdateAt: note.lastUpdateAt,
                      content: note.content,
                      onTap: () => onEditNote(note),
                      onDelete: () => onDeleteNote(note.id),
                    );
                  },
                ),
              ),
          ],
        ),
      ),

// =================================================== Floating Action Button ===================================================
      floatingActionButton: FloatingActionButton(
        onPressed: onAddNote,
        backgroundColor: AppTheme.buttonColor,
        foregroundColor: AppTheme.titleColor,
        shape: const CircleBorder(),
        elevation: 0,
        child: const Icon(Icons.add),
      ),
    );
  }
}
