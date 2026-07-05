import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../global_widgets/app_snack_bar.dart';
import '../../../../global_widgets/primary_button.dart';
import '../../domain/models/note.dart';
import '../viewmodel/notes_viewmodel.dart';

/// Add / Edit Note Screen. A single screen reused for both flows: when [note]
/// is null it creates a new note; otherwise it edits the existing one.
class AddEditNoteScreen extends ConsumerStatefulWidget {
  const AddEditNoteScreen({super.key, this.note});

  final Note? note;

  bool get isEditing => note != null;

  @override
  ConsumerState<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends ConsumerState<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.note?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await ref.read(notesControllerProvider.notifier).saveNote(
          existing: widget.note,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
        );

    if (!mounted) return;
    if (ok) {
      AppSnackBar.success(
        context,
        widget.isEditing ? 'Note updated' : 'Note added',
      );
      context.pop();
    } else {
      AppSnackBar.error(context, 'Failed to save note');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Reflect the controller's loading state on the Save button.
    final isSaving = ref.watch(notesControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Note' : 'Add Note',
          style: AppTextStyles.title,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Title', style: AppTextStyles.noteTitle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Enter a title',
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Title cannot be empty'
                          : null,
                ),
                const SizedBox(height: 20),
                const Text('Description', style: AppTextStyles.noteTitle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: 'Write your note...',
                  ),
                ),
                const Spacer(),
                PrimaryButton(
                  label: widget.isEditing ? 'Update Note' : 'Save Note',
                  isLoading: isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
