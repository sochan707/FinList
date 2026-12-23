import 'package:flutter/material.dart';

import '../../services/note_service.dart';
import '../../widgets/NoteWidget.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  NoteService noteService = NoteService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
// =================================================== Page Title ===================================================
            const Text(
              "Notes",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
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
              const Text("No note yet", style: TextStyle(fontSize: 12))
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
                    return NoteWidget(
                      title: noteService.notes[index].title!,
                      lastUpdateAt: noteService.notes[index].lastUpdateAt,
                      content: noteService.notes[index].content,
                    );
                  },
                ),
              ),
            NoteWidget(title: 'TITLE', lastUpdateAt: DateTime.now(), content: 'jdafjkahskdjfhkhjgfdsgjhjgfjsajkfkjhsJKFHDashjkdhSAHFJKSJBIUKJkhjkhkihlkdanfkjnejdbjdx nbm,xcjdgadbzbnj,,zendx. ,,,zs8u fanlz,sm fuwbse nodjflsdkfameposltybhdxndmja')
          ],
        ),
      ),

// =================================================== Floating Action Button ===================================================
      floatingActionButton: FloatingActionButton(
        onPressed: (){},
        shape: const CircleBorder(),
        elevation: 0,
        child: const Icon(Icons.add),
      ),
    );
  }
}
