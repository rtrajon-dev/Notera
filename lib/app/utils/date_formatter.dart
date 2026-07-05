import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// Formats a Firestore [Timestamp] into a short, human-friendly label:
/// "Just now", "5m ago", "3h ago", "2d ago", or an absolute date for older notes.
String formatNoteTime(Timestamp? timestamp) {
  if (timestamp == null) return '';

  final date = timestamp.toDate();
  final diff = DateTime.now().difference(date);

  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat('MMM d, yyyy').format(date);
}
