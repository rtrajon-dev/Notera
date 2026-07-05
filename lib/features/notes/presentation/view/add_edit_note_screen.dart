import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../global_widgets/app_snack_bar.dart';
import '../../../../global_widgets/confirmation_dialog.dart';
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

  late final String _initialTitle;
  late final String _initialDescription;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _initialTitle = widget.note?.title ?? '';
    _initialDescription = widget.note?.description ?? '';
    _titleController = TextEditingController(text: _initialTitle);
    _descriptionController = TextEditingController(text: _initialDescription);
    _titleController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Tracks whether the form differs from its initial values, so we only guard
  /// the back navigation when there are genuinely unsaved edits.
  void _onFieldChanged() {
    final dirty =
        _titleController.text != _initialTitle ||
        _descriptionController.text != _initialDescription;
    if (dirty != _isDirty) setState(() => _isDirty = dirty);
  }

  /// Asks the user to confirm before discarding unsaved changes.
  Future<bool> _confirmDiscard() {
    return ConfirmationDialog.show(
      context,
      title: 'Discard changes?',
      message: 'Your unsaved changes will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
    );
  }

  /// Deletes the current note (edit mode only) after confirmation, then returns
  /// to the list. Uses a direct pop so it isn't blocked by the discard guard.
  Future<void> _delete() async {
    final note = widget.note;
    if (note == null) return;

    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete note',
      message: 'Are you sure you want to delete "${note.title}"?',
    );
    if (!confirmed || !mounted) return;

    final ok = await ref
        .read(notesControllerProvider.notifier)
        .deleteNote(note.id);
    if (!mounted) return;
    if (ok) {
      AppSnackBar.success(context, 'Note deleted');
      context.pop();
    } else {
      AppSnackBar.error(context, 'Failed to delete note');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await ref
        .read(notesControllerProvider.notifier)
        .saveNote(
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

    return PopScope(
      // Allow leaving freely unless there are unsaved edits.
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldDiscard = await _confirmDiscard();
        if (shouldDiscard && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? 'Edit Note' : 'Add Note',
            style: AppTextStyles.title,
          ),
          actions: [
            if (widget.isEditing)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete',
                onPressed: _delete,
              ),
          ],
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
      ),
    );
  }
}
