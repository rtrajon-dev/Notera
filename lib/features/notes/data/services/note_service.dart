import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/note.dart';

/// Data layer: all Cloud Firestore access for notes lives here (repository
/// pattern). The presentation layer never touches Firestore directly.
class NoteService {
  NoteService(this._firestore);

  final FirebaseFirestore _firestore;

  static const String _collectionName = 'notes';

  CollectionReference<Map<String, dynamic>> get _notes =>
      _firestore.collection(_collectionName);

  /// Real-time stream of all notes, newest first. Powers the list screen.
  Stream<List<Note>> watchNotes() {
    return _notes
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Note.fromDoc).toList());
  }

  /// Create — adds a new note document.
  Future<void> addNote({
    required String title,
    required String description,
  }) {
    final note = Note(id: '', title: title, description: description);
    return _notes.add(note.toMap(isNew: true));
  }

  /// Update — edits an existing note by its document ID.
  Future<void> updateNote({
    required String id,
    required String title,
    required String description,
  }) {
    final note = Note(id: id, title: title, description: description);
    return _notes.doc(id).update(note.toMap());
  }

  /// Delete — removes a note by its document ID.
  Future<void> deleteNote(String id) => _notes.doc(id).delete();
}

/// Firestore instance provider (kept separate so it can be overridden in tests).
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// Injects [NoteService] into the widget tree via Riverpod.
final noteServiceProvider = Provider<NoteService>(
  (ref) => NoteService(ref.watch(firestoreProvider)),
);
