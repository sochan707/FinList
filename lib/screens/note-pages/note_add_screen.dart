import 'package:flutter/material.dart';
import '../../models/Note.dart';
import '../../theme/app_theme.dart';

class NoteAddScreen extends StatefulWidget {
  const NoteAddScreen({super.key, this.existingNote});
  final Note? existingNote;

  @override
  State<NoteAddScreen> createState() => _NoteAddScreenState();
}

class _NoteAddScreenState extends State<NoteAddScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  final formKey = GlobalKey<FormState>();

 

  @override
  //opening an existing note
  void initState() {
  super.initState();
  if (widget.existingNote != null) {
    titleController.text = widget.existingNote!.title ?? '';
    contentController.text = widget.existingNote!.content;
  }
}
 @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  void onSave() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Note newNote = Note( title: titleController.text.trim(),content: contentController.text.trim(),
    );
    Navigator.pop(context, newNote);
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon( Icons.arrow_back_ios,size: 16,color: AppTheme.textColor,
                  ),
                  label: const Text('Notes', style: TextStyle(fontSize: 20,fontWeight: FontWeight.w600,color: AppTheme.titleColor,
                    ),
                  ),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero,overlayColor: Colors.transparent,
                  ),
                ),
                TextButton(
                  onPressed: onSave,
                  style: TextButton.styleFrom(overlayColor: Colors.transparent, ),
                  child: const Text('Save',style: TextStyle( fontSize: 18,color: AppTheme.textColor,),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Input note with validation
            Form(
              key: formKey,
              child: TextFormField(
                controller: titleController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a note title';
                  }
                  return null;
                },
                style: const TextStyle( fontSize: 24,fontWeight: FontWeight.bold,color: AppTheme.titleColor,
                ),
                decoration: const InputDecoration(
                  hintText: 'Notes Title', hintStyle: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,color: AppTheme.titleColor,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // place to write content
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.taskCardColor, borderRadius: BorderRadius.circular(16),border: const Border(left: BorderSide(color: AppTheme.buttonColor,width: 5,),
                  ),
                ),
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(fontSize: 16, color: AppTheme.titleColor,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Start writing...', hintStyle: TextStyle( fontSize: 16,color: AppTheme.textColor,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}