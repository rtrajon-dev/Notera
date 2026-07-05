# Notera — Notes Management App

A **Notes Management Application** built with **Flutter** and **Cloud Firestore**.
Users can **create, view, update, and delete** notes (each with a title and
description), stored and synced in real time in Firebase.

Built with a clean **feature-first MVVM** architecture using **Riverpod** and
**go_router**, and a **Material 3** UI.

> 📄 Full requirements are documented in [SRS.md](SRS.md).

---

## Features

| Requirement | Status |
|-------------|--------|
| **Create** a note (title + description) | ✅ |
| **View** all notes in a real-time list (newest first) | ✅ |
| **Update** an existing note | ✅ |
| **Delete** a note — swipe-to-delete **and** a delete action in the edit screen | ✅ |
| Input validation (title required) | ✅ |
| Loading, empty, and error states | ✅ |
| Confirmation dialogs (delete / discard unsaved changes) | ✅ |
| Relative timestamps on each note ("5m ago") | ✅ |
| Custom app icon + native splash screen | ✅ |

---

## Screenshots

| Notes List | Add Note | Edit Note |
|:----------:|:--------:|:---------:|
| ![Notes List](screenshots/notes_list.jpg) | ![Add Note](screenshots/add_note.jpg) | ![Edit Note](screenshots/edit_note.jpg) |

| Empty State | Validation | Swipe to Delete |
|:-----------:|:----------:|:---------------:|
| ![Empty State](screenshots/empty_state.jpg) | ![Validation](screenshots/validation.jpg) | ![Swipe to Delete](screenshots/swipe_to_delete.jpg) |

| Delete Confirmation | Discard Changes | Splash Screen |
|:-------------------:|:---------------:|:-------------:|
| ![Delete Confirmation](screenshots/delete_confirmation.jpg) | ![Discard Changes](screenshots/discard_changes.jpg) | ![Splash Screen](screenshots/splash.jpg) |

| App Icon (Home Screen) |
|:----------------------:|
| ![App Icon on Home Screen](screenshots/home_screen_icon.jpg) |

---

## Tech stack

| Concern | Package / Tool | Version |
|---------|----------------|---------|
| Framework | Flutter | 3.41.7 (pinned via FVM) |
| Language | Dart | `^3.11.5` |
| State management | `flutter_riverpod` | `^2.6.1` |
| Navigation | `go_router` | `^14.6.2` |
| Backend / Database | `firebase_core`, `cloud_firestore` | `^3.8.0`, `^5.6.0` |
| Date formatting | `intl` | `^0.20.1` |
| App icon (tooling) | `flutter_launcher_icons` | `^0.14.4` |
| Splash screen (tooling) | `flutter_native_splash` | `^2.4.7` |

---

## Prerequisites

- **Flutter SDK** — this project is pinned to **Flutter 3.41.7** via [FVM](https://fvm.app).
- **FVM** (Flutter Version Management) — recommended, so you build against the exact
  pinned version (see `.fvmrc`). Optional if your global Flutter is compatible.
- A **Firebase project** with **Cloud Firestore** enabled (the repo already ships a
  working config — see [Firebase setup](#3-firebase-setup)).

### Installing FVM

```bash
# install FVM (via Dart)
dart pub global activate fvm

# from the project root — installs the pinned Flutter version (reads .fvmrc)
fvm install
```

After this, prefix Flutter/Dart commands with `fvm` (e.g. `fvm flutter run`). This
guarantees everyone builds with **Flutter 3.41.7** regardless of their global setup.

> Not using FVM? Just drop the `fvm` prefix from every command below and use your
> own Flutter install (needs Dart `^3.11.5`).

---

## Getting started

### 1. Clone

```bash
git clone https://github.com/rtrajon-dev/Notera.git
cd Notera
```

### 2. Install dependencies

```bash
fvm flutter pub get
```

### 3. Firebase setup

This repo already includes a generated `lib/firebase_options.dart` configured for
**Android** and **Web**, so it runs out of the box on those platforms **if** the
backing Firebase project's Firestore is reachable.

To point the app at **your own** Firebase project instead:

```bash
# one-time tooling
dart pub global activate flutterfire_cli

# from the project root — regenerates lib/firebase_options.dart
flutterfire configure --platforms=android,web
```

Then, in the [Firebase console](https://console.firebase.google.com):

1. **Build → Firestore Database → Create database → Start in test mode.**
2. Set the security rules (see [below](#firestore-security-rules)) and **Publish**.
3. The `notes` collection is created automatically the first time you save a note.

### 4. Run

```bash
fvm flutter run              # pick a connected device/emulator
fvm flutter run -d chrome    # fastest way to test on web
```

### 5. (Optional) Regenerate the icon / splash

The launcher icon and splash are generated from `assets/app_icon.png` and
`assets/splash_logo.png`:

```bash
fvm dart run flutter_launcher_icons
fvm dart run flutter_native_splash:create
```

---

## Firestore data model

Collection: **`notes`** — one document per note.

| Field | Type | Description |
|-------|------|-------------|
| `title` | String | Note title (required) |
| `description` | String | Note body |
| `createdAt` | Timestamp | Set on create; the list is ordered by this (newest first) |
| `updatedAt` | Timestamp | Refreshed on every write |

The Firestore **document ID** is the note's unique identifier, used for update and
delete operations.

### Firestore security rules

Demo/assignment scope — open access, no authentication:

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /notes/{noteId} {
      allow read, write: if true; // demo only — tighten with auth in production
    }
  }
}
```

---

## Architecture

Feature-first **MVVM** with **Riverpod** (state) and **go_router** (navigation).
Each feature is self-contained under `data` (Firestore access), `domain` (models),
and `presentation` (view / viewmodel / widgets).

```
lib/
├── main.dart                     # Entry point → bootstrap()
├── bootstrap.dart                # Firebase init + ProviderScope + runApp
├── firebase_options.dart         # FlutterFire config (android + web)
├── app/                          # App-wide infrastructure
│   ├── app.dart                  # Root MaterialApp.router
│   ├── router/                   # go_router config + route constants
│   ├── theme/                    # Colors, text styles, Material 3 ThemeData
│   └── utils/                    # Helpers (date formatter)
├── features/
│   └── notes/                    # The Notes feature (self-contained)
│       ├── data/services/        # note_service.dart — Firestore CRUD (repository)
│       ├── domain/models/        # note.dart — model + (de)serialization
│       └── presentation/
│           ├── view/             # notes_list_screen, add_edit_note_screen
│           ├── viewmodel/        # notes_viewmodel — Riverpod providers/controller
│           └── widgets/          # note_card, empty_notes_view
└── global_widgets/               # Shared UI (button, dialog, snackbar)
```

### Layer responsibilities
- **data** — talks to Cloud Firestore only (`NoteService`).
- **domain** — plain models (`Note`), no Flutter/Firebase UI code.
- **presentation** — `view` (screens), `viewmodel` (Riverpod state), `widgets` (pieces).

### CRUD → Firestore mapping

| Operation | Method | Firestore call |
|-----------|--------|----------------|
| Create | `addNote()` | `collection('notes').add(...)` |
| Read | `watchNotes()` | `collection('notes').orderBy('createdAt', descending: true).snapshots()` |
| Update | `updateNote()` | `doc(id).update(...)` |
| Delete | `deleteNote()` | `doc(id).delete()` |

---

## Theme

Material 3 with a seed-based color scheme:

- **Primary:** `#4C6FFF` (indigo)
- **Accent:** `#E6B84C` (gold — used in the app icon & splash)
- **Background:** `#F6F7FB`

---

## Project info

Built as an assignment: a Flutter + Cloud Firestore notes app demonstrating full
CRUD. See [SRS.md](SRS.md) for the complete Software Requirements Specification.
