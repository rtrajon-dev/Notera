import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../global_widgets/app_snack_bar.dart';
import '../../../../global_widgets/confirmation_dialog.dart';
import '../../domain/models/note.dart';
import '../viewmodel/notes_viewmodel.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_card.dart';

/// Notes List Screen — displays all notes from Firestore in real time and
/// hosts the Create (FAB) and Delete actions.
class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete note',
      message: 'Are you sure you want to delete "${note.title}"?',
    );
    if (!confirmed || !context.mounted) return;

    final ok = await ref
        .read(notesControllerProvider.notifier)
        .deleteNote(note.id);
    if (!context.mounted) return;
    ok
        ? AppSnackBar.success(context, 'Note deleted')
        : AppSnackBar.error(context, 'Failed to delete note');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: Text('My Notes', style: AppTextStyles.title)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed(AppRoutes.addEditNoteName),
        child: const Icon(Icons.add),
      ),
      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Something went wrong.\n$err',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ),
        ),
        data: (notes) {
          if (notes.isEmpty) return const EmptyNotesView();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Dismissible(
                key: ValueKey(note.id),
                direction: DismissDirection.endToStart,
                // Show the confirm dialog and delete on confirm, but always
                // return false: the Firestore stream removes the item on the
                // next snapshot, so we never let Dismissible drop it itself
                // (which would assert "dismissed widget still in tree").
                confirmDismiss: (_) async {
                  await _confirmDelete(context, ref, note);
                  return false;
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: NoteCard(
                  note: note,
                  onTap: () =>
                      context.pushNamed(AppRoutes.addEditNoteName, extra: note),
                  onDelete: () => _confirmDelete(context, ref, note),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
