import 'package:cloud_firestore/cloud_firestore.dart';

/// Domain model for a single note.
///
/// A note maps 1:1 to a Firestore document in the `notes` collection. The
/// document ID is the note's [id] and is used for update/delete operations.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.description,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  /// Builds a [Note] from a Firestore document snapshot.
  factory Note.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Note(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  /// Serializes to a Firestore map. `createdAt` is only stamped on create;
  /// `updatedAt` is refreshed on every write.
  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'title': title,
      'description': description,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Note copyWith({String? title, String? description}) {
    return Note(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
