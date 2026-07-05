import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/notes/domain/models/note.dart';
import '../../features/notes/presentation/view/add_edit_note_screen.dart';
import '../../features/notes/presentation/view/notes_list_screen.dart';
import 'app_routes.dart';

/// Central go_router configuration.
///
/// The Add/Edit screen is a single route reused for both create and edit — an
/// optional [Note] passed via `extra` decides the mode (null = create).
class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.notesList,
    routes: [
      GoRoute(
        path: AppRoutes.notesList,
        name: AppRoutes.notesListName,
        builder: (context, state) => const NotesListScreen(),
      ),
      GoRoute(
        path: AppRoutes.addEditNote,
        name: AppRoutes.addEditNoteName,
        builder: (context, state) {
          // `extra` carries the note to edit, or null to create a new one.
          final note = state.extra is Note ? state.extra as Note : null;
          return AddEditNoteScreen(note: note);
        },
      ),
    ],
  );
}
