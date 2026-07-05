import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/note_service.dart';
import '../../domain/models/note.dart';

/// Real-time list of notes for the list screen. Exposes the Firestore stream
/// as an `AsyncValue`, giving the UI loading / error / data states for free.
final notesStreamProvider = StreamProvider.autoDispose<List<Note>>((ref) {
  return ref.watch(noteServiceProvider).watchNotes();
});

/// Handles create/update/delete mutations and tracks their in-flight state.
/// The list itself updates reactively through [notesStreamProvider], so this
/// controller only needs to report progress/errors for the save & delete
/// actions.
class NotesController extends StateNotifier<AsyncValue<void>> {
  NotesController(this._service) : super(const AsyncData(null));

  final NoteService _service;

  Future<bool> saveNote({
    Note? existing,
    required String title,
    required String description,
  }) async {
    state = const AsyncLoading();
    try {
      if (existing == null) {
        await _service.addNote(title: title, description: description);
      } else {
        await _service.updateNote(
          id: existing.id,
          title: title,
          description: description,
        );
      }
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> deleteNote(String id) async {
    state = const AsyncLoading();
    try {
      await _service.deleteNote(id);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}

final notesControllerProvider =
    StateNotifierProvider<NotesController, AsyncValue<void>>(
      (ref) => NotesController(ref.watch(noteServiceProvider)),
    );
