# Software Requirements Specification (SRS)

## Notes Management Application

| Field | Detail |
|-------|--------|
| **Project Title** | Notes Management Application (Notera) |
| **Platform** | Flutter (Android / iOS / Web) |
| **Backend / Database** | Google Cloud Firestore (Firebase) |
| **Document Version** | 1.0 |
| **Date** | 05 July 2026 |
| **Status** | Final |

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Overall Description](#2-overall-description)
3. [System Features & Functional Requirements](#3-system-features--functional-requirements)
4. [External Interface Requirements](#4-external-interface-requirements)
5. [Data Design (Firestore)](#5-data-design-firestore)
6. [Non-Functional Requirements](#6-non-functional-requirements)
7. [System Architecture](#7-system-architecture)
8. [Use Case Descriptions](#8-use-case-descriptions)
9. [User Stories](#9-user-stories)
10. [Assumptions & Dependencies](#10-assumptions--dependencies)
11. [Acceptance Criteria](#11-acceptance-criteria)
12. [Deliverables](#12-deliverables)
13. [Future Enhancements](#13-future-enhancements)
14. [Appendix](#14-appendix)

---

## 1. Introduction

### 1.1 Purpose
This document defines the **Software Requirements Specification (SRS)** for the *Notes Management Application*. The application allows users to **Create, Read, Update, and Delete (CRUD)** personal notes, where each note consists of a **title** and a **description**. This SRS describes the functional and non-functional requirements, the system architecture, and the data model built on **Cloud Firestore**.

This document serves as the primary reference and agreement between the developer and the evaluator regarding what the system must do.

### 1.2 Project Goal
To demonstrate practical implementation of CRUD operations in Flutter using Cloud Firestore, while delivering a simple, reliable, and user-friendly note-taking experience.

### 1.3 Scope
The Notes Management Application is a cross-platform application built with **Flutter** and integrated with **Cloud Firestore** as a real-time NoSQL database.

The system **will**:
- Let users add a new note (title + description).
- Display all stored notes in a scrollable list, updated in real time.
- Let users edit an existing note.
- Let users delete a note.
- Persist all data in Cloud Firestore so notes survive app restarts.

The system **will not** (in this version):
- Provide user authentication / multi-user accounts.
- Support attachments, images, or rich-text formatting.
- Provide advanced offline conflict resolution beyond Firestore's default cache.

### 1.4 Definitions, Acronyms, and Abbreviations

| Term | Definition |
|------|------------|
| **SRS** | Software Requirements Specification |
| **CRUD** | Create, Read, Update, Delete |
| **Firestore** | Cloud Firestore, a NoSQL document database by Firebase |
| **UI** | User Interface |
| **Document** | A single Firestore record (one note) |
| **Collection** | A group of Firestore documents (all notes) |
| **Widget** | The basic building block of a Flutter UI |
| **Stream** | A continuous flow of data used to update the UI in real time |

### 1.5 Intended Audience
- **Course Instructor / Evaluator** – to assess requirement coverage and completeness.
- **Developer (Student)** – to guide implementation.
- **Future Maintainers** – to understand system behavior.

### 1.6 References
- Flutter Official Documentation — https://docs.flutter.dev
- Cloud Firestore Documentation — https://firebase.google.com/docs/firestore
- IEEE Std 830-1998, Recommended Practice for Software Requirements Specifications.

---

## 2. Overall Description

### 2.1 Product Perspective
The application is a **standalone client** that communicates directly with **Cloud Firestore** over the internet. It follows a simple client–server model where the Flutter app is the client and Firestore is the managed cloud backend. No custom server or middleware is required.

```
┌──────────────┐        ┌────────────────────┐        ┌─────────────────┐
│  Flutter App │ <───>  │  Firebase SDK /     │ <───>  │ Cloud Firestore │
│  (UI + Logic)│        │  Firestore Plugin   │        │  (NoSQL Cloud)  │
└──────────────┘        └────────────────────┘        └─────────────────┘
```

### 2.2 Product Functions (Summary)
- **Create Note** — Add a note with a title and description.
- **View Notes** — Read and display all notes in a list, updated in real time.
- **Update Note** — Modify the title/description of an existing note.
- **Delete Note** — Permanently remove a note.

### 2.3 User Characteristics
The target user is any individual who needs a lightweight note-taking tool. No technical knowledge is required; the user only needs to operate a smartphone/browser and type text.

### 2.4 Operating Environment
| Component | Requirement |
|-----------|-------------|
| Client OS | Android 6.0+, iOS 12+, or a modern web browser |
| Framework | Flutter SDK 3.x, Dart 3.x |
| Backend | Firebase project with Cloud Firestore enabled |
| Connectivity | Active internet connection (Firestore offline cache available) |

### 2.5 Design & Implementation Constraints
- Must be developed using **Flutter** and **Dart**.
- The UI must use Flutter's **Material 3 (Material You)** design system (`useMaterial3: true`), with a seed-based color scheme (`ColorScheme.fromSeed`).
- Must use **Cloud Firestore** as the database.
- Must follow Firestore security rules appropriate for the assignment scope.
- Source code must be hosted in a **public GitHub repository**.

---

## 3. System Features & Functional Requirements

Each requirement has a unique ID (FR-x) for traceability.

### 3.1 FR-1: Create Note
**Description:** The user can create a new note by entering a title and description.

**Trigger:** User taps the **"+" / Add** button on the Notes List Screen and submits the form.

**Inputs:** `title` (String), `description` (String).

**Process:**
1. System displays the Add Note screen with two text fields.
2. User enters a title and description.
3. System validates that the title is not empty.
4. On save, the system writes a new document to the `notes` collection in Firestore, including a `createdAt` timestamp.

**Requirements:**
- FR-1.1: The system **shall** provide input fields for title and description.
- FR-1.2: The system **shall** validate that the title field is not empty before saving.
- FR-1.3: The system **shall** store the note in Firestore with a timestamp.
- FR-1.4: The system **shall** return the user to the Notes List Screen after a successful save.

### 3.2 FR-2: View Notes
**Description:** The user can view all stored notes in a list.

**Trigger:** App launch / opening the Notes List Screen.

**Process:**
1. System subscribes to the `notes` collection using a Firestore **stream**.
2. Notes are displayed in a scrollable list, ordered by `createdAt` (newest first).
3. The list updates automatically (real time) when data changes.

**Requirements:**
- FR-2.1: The system **shall** retrieve all notes from Firestore.
- FR-2.2: The system **shall** display each note's title and description.
- FR-2.3: The system **shall** update the list in real time using a `StreamBuilder`.
- FR-2.4: The system **shall** display an "No notes available" message when the collection is empty.
- FR-2.5: The system **shall** display a loading indicator while data is being fetched.

### 3.3 FR-3: Update Note
**Description:** The user can edit the title and/or description of an existing note.

**Trigger:** User taps a note (or an Edit icon) in the list.

**Process:**
1. System opens the Edit Note screen pre-filled with the selected note's data.
2. User modifies the fields.
3. On save, the system updates the corresponding Firestore document by its document ID and sets `updatedAt`.

**Requirements:**
- FR-3.1: The system **shall** open an editable form pre-populated with existing values.
- FR-3.2: The system **shall** update the correct Firestore document using its unique ID.
- FR-3.3: The system **shall** validate the title is not empty before updating.
- FR-3.4: The system **shall** reflect the change in the list immediately.

### 3.4 FR-4: Delete Note
**Description:** The user can permanently remove a note.

**Trigger:** User taps the Delete icon (or swipes to delete) on a note.

**Process:**
1. System shows a confirmation dialog.
2. On confirmation, the system deletes the document from Firestore by its ID.

**Requirements:**
- FR-4.1: The system **shall** provide a delete action for each note.
- FR-4.2: The system **shall** ask for confirmation before deleting.
- FR-4.3: The system **shall** remove the document from Firestore.
- FR-4.4: The system **shall** update the list immediately after deletion.

### 3.5 Supporting Functional Requirements
- FR-5: **Navigation** — The system **shall** allow navigation between the Notes List screen and the Add/Edit Note screen.
- FR-6: **Validation** — The system **shall** validate that the title is not empty (description optional but recommended non-empty).
- FR-7: **Note Identification** — Each note **shall** have a unique Firestore document ID used for update and delete.
- FR-8: **Error Handling** — The system **shall** show meaningful messages on Firestore failure, validation failure, or no network.
- FR-9: **Feedback** — The system **shall** confirm successful create/update/delete actions (e.g., via a snackbar).

### 3.6 Requirements Traceability Matrix

| Req ID | Feature | Screen | Firestore Operation |
|--------|---------|--------|---------------------|
| FR-1 | Create Note | Add Note Screen | `collection.add()` |
| FR-2 | View Notes | Notes List Screen | `collection.snapshots()` |
| FR-3 | Update Note | Edit Note Screen | `doc(id).update()` |
| FR-4 | Delete Note | Notes List Screen | `doc(id).delete()` |

---

## 4. External Interface Requirements

### 4.1 User Interfaces
The application is built with Flutter's **Material 3 (Material You)** design
system. A single seed color drives a consistent `ColorScheme` across all
components (AppBar, cards, buttons, text fields, FAB, dialogs), giving the app a
modern, cohesive look with minimal custom styling.

The application consists of two primary screens.

**1. Notes List Screen**
- AppBar with the app title (e.g., "My Notes").
- A scrollable list of note cards (title + description preview).
- Each card has Edit and Delete actions.
- A Floating Action Button (**+**) to add a new note.
- Empty-state message when there are no notes.

**2. Add / Edit Note Screen**
- Text field for **Title**.
- Multi-line text field for **Description**.
- **Save** and **Cancel** actions.
- Reused for both creating (empty fields) and editing (pre-filled fields).

#### 4.1.1 Wireframe (Text Mockup)

```
NOTES LIST SCREEN                    ADD / EDIT NOTE SCREEN
┌───────────────────────────┐        ┌───────────────────────────┐
│  My Notes                 │        │  ← Add Note               │
├───────────────────────────┤        ├───────────────────────────┤
│ ┌───────────────────────┐ │        │  Title                    │
│ │ Shopping List      ✎ 🗑│ │        │  ┌─────────────────────┐  │
│ │ Milk, eggs, bread...  │ │        │  │                     │  │
│ └───────────────────────┘ │        │  └─────────────────────┘  │
│ ┌───────────────────────┐ │        │  Description              │
│ │ Meeting Notes      ✎ 🗑│ │        │  ┌─────────────────────┐  │
│ │ Discuss Q3 roadmap... │ │        │  │                     │  │
│ └───────────────────────┘ │        │  │                     │  │
│                           │        │  └─────────────────────┘  │
│                    ┌────┐ │        │       ┌───────────┐       │
│                    │ +  │ │        │       │   SAVE    │       │
│                    └────┘ │        │       └───────────┘       │
└───────────────────────────┘        └───────────────────────────┘
```

### 4.2 Hardware Interfaces
Standard smartphone/tablet touchscreen or desktop browser. No specialized hardware required.

### 4.3 Software Interfaces
| Interface | Description |
|-----------|-------------|
| `firebase_core` | Initializes the Firebase app. |
| `cloud_firestore` | Provides the Firestore CRUD API and real-time streams. |
| Firestore gRPC/REST | Underlying protocol handled by the SDK. |

### 4.4 Communication Interfaces
- HTTPS / gRPC connection to Firebase servers, managed automatically by the Firebase SDK.

---

## 5. Data Design (Firestore)

### 5.1 Collection Structure
All notes are stored in a single top-level collection named **`notes`**.

```
notes (collection)
 └── {autoGeneratedDocumentId} (document)
      ├── title:       String
      ├── description: String
      ├── createdAt:   Timestamp
      └── updatedAt:   Timestamp
```

### 5.2 Note Document Schema

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` (document ID) | String | Auto | Unique identifier generated by Firestore. |
| `title` | String | Yes | The title of the note. |
| `description` | String | No | The body/content of the note. |
| `createdAt` | Timestamp | Yes | Time the note was created (used for ordering). |
| `updatedAt` | Timestamp | No | Time the note was last modified. |

> The **document ID** is auto-generated by Firestore and used as the unique key for update and delete operations.

### 5.3 Example Document (JSON)
```json
{
  "title": "Shopping List",
  "description": "Milk, eggs, bread, and coffee",
  "createdAt": "2026-07-05T10:30:00Z",
  "updatedAt": "2026-07-05T10:30:00Z"
}
```

### 5.4 Firestore Security Rules (Assignment Scope)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /notes/{noteId} {
      // Open access for demo/assignment purposes.
      // Tighten with authentication in production.
      allow read, write: if true;
    }
  }
}
```

---

## 6. Non-Functional Requirements

| ID | Category | Requirement |
|----|----------|-------------|
| NFR-1 | Performance | The notes list **shall** load within ~2 seconds under normal network conditions. |
| NFR-2 | Performance | Create/Update/Delete operations **shall** reflect in the UI within ~1 second via the real-time stream. |
| NFR-3 | Reliability | Data **shall** persist reliably in Firestore across app restarts. |
| NFR-4 | Reliability | The app **shall** handle network errors gracefully with user-friendly messages. |
| NFR-5 | Usability | The UI **shall** be clean, minimal, and intuitive, requiring no training. |
| NFR-6 | Usability | Interactive elements **shall** provide visual feedback (spinners, snackbars). |
| NFR-7 | Usability | The UI **shall** follow the **Material 3** design system for a consistent, modern look across all screens. |
| NFR-8 | Security | Communication with Firestore **shall** occur over HTTPS; security rules **shall** be configured. |
| NFR-9 | Maintainability | Code **shall** be layered (UI, model, service) with a `NoteService` encapsulating Firestore logic. |
| NFR-10 | Portability | The app **shall** run on Android, iOS, and Web from a single Flutter codebase. |
| NFR-11 | Scalability | The Firestore NoSQL model **shall** support growth in the number of notes without schema changes. |

---

## 7. System Architecture

### 7.1 Architecture Overview
The application follows a lightweight **layered architecture**:

```
┌─────────────────────────────────────────────┐
│              PRESENTATION LAYER              │
│   NotesListScreen  •  AddEditNoteScreen      │
│   (Widgets, StreamBuilder, Forms)            │
├─────────────────────────────────────────────┤
│                 SERVICE LAYER                │
│   NoteService  (addNote, getNotes,           │
│                 updateNote, deleteNote)      │
├─────────────────────────────────────────────┤
│                  MODEL LAYER                 │
│   Note (id, title, description, timestamps)  │
│   fromFirestore() / toMap()                  │
├─────────────────────────────────────────────┤
│                  DATA LAYER                  │
│           Cloud Firestore (notes)            │
└─────────────────────────────────────────────┘
```

### 7.2 Project Structure
The project follows a **feature-first (MVVM)** organization using **Riverpod**
for state management and **go_router** for navigation. Each feature is
self-contained under `data` (Firestore access), `domain` (models), and
`presentation` (view / viewmodel / widgets).

```
lib/
 ├── main.dart                         # Entry point → bootstrap()
 ├── bootstrap.dart                    # Firebase init + ProviderScope + runApp
 ├── firebase_options.dart             # Generated by `flutterfire configure`
 ├── app/                              # App-wide infrastructure
 │    ├── app.dart                     # Root MaterialApp.router
 │    ├── router/                      # go_router config + route constants
 │    │    ├── app_router.dart
 │    │    └── app_routes.dart
 │    └── theme/                       # Colors, text styles, ThemeData
 │         ├── app_colors.dart
 │         ├── app_text_styles.dart
 │         └── app_theme.dart
 ├── features/
 │    └── notes/                       # Notes feature (self-contained)
 │         ├── data/
 │         │    └── services/
 │         │         └── note_service.dart      # Firestore CRUD (repository)
 │         ├── domain/
 │         │    └── models/
 │         │         └── note.dart               # Note model + (de)serialization
 │         └── presentation/
 │              ├── view/
 │              │    ├── notes_list_screen.dart       # View + Delete
 │              │    └── add_edit_note_screen.dart    # Create + Update
 │              ├── viewmodel/
 │              │    └── notes_viewmodel.dart          # Riverpod providers/controller
 │              └── widgets/
 │                   ├── note_card.dart
 │                   └── empty_notes_view.dart
 └── global_widgets/                   # Shared UI (button, dialog, snackbar)
      ├── primary_button.dart
      ├── confirmation_dialog.dart
      └── app_snack_bar.dart
```

### 7.3 CRUD-to-Firestore Mapping

| Operation | Method | Firestore Call |
|-----------|--------|----------------|
| Create | `addNote(title, desc)` | `collection('notes').add({...})` |
| Read | `watchNotes()` | `collection('notes').orderBy('createdAt', descending: true).snapshots()` |
| Update | `updateNote(id, title, desc)` | `collection('notes').doc(id).update({...})` |
| Delete | `deleteNote(id)` | `collection('notes').doc(id).delete()` |

---

## 8. Use Case Descriptions

### 8.1 Use Case Diagram (Text)
```
            ┌──────────────────────────────┐
            │     Notes Management App     │
            │                              │
  ┌──────┐  │   ( Create Note )            │
  │      │──┼──►( View Notes  )            │
  │ User │  │   ( Update Note )            │
  │      │  │   ( Delete Note )            │
  └──────┘  │                              │
            └──────────────────────────────┘
```

### 8.2 Detailed Use Case: Create Note

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-1 |
| **Actor** | User |
| **Precondition** | App is open; internet available. |
| **Main Flow** | 1. User taps **+**. 2. Enters title & description. 3. Taps Save. 4. Note is stored and shown in list. |
| **Alternate Flow** | 3a. Title empty → validation error shown; save blocked. |
| **Postcondition** | New note exists in Firestore. |

### 8.3 Detailed Use Case: View Notes

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-2 |
| **Actor** | User |
| **Precondition** | App is open. |
| **Main Flow** | 1. System reads the `notes` stream. 2. Displays notes in a list (newest first). |
| **Alternate Flow** | 1a. No notes → "No notes available" is shown. |
| **Postcondition** | All notes are visible and kept in sync. |

### 8.4 Detailed Use Case: Update Note

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-3 |
| **Actor** | User |
| **Precondition** | At least one note exists. |
| **Main Flow** | 1. User taps a note. 2. Edits fields. 3. Taps Save. 4. Firestore document is updated. |
| **Postcondition** | The note's data is changed in Firestore. |

### 8.5 Detailed Use Case: Delete Note

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-4 |
| **Actor** | User |
| **Precondition** | At least one note exists. |
| **Main Flow** | 1. User taps Delete. 2. Confirms in dialog. 3. Document removed from Firestore. |
| **Alternate Flow** | 2a. User cancels → no change. |
| **Postcondition** | The note no longer exists. |

---

## 9. User Stories

- As a user, I want to **add a note** so that I can save important information.
- As a user, I want to **see all my notes** in one place so that I can review them easily.
- As a user, I want to **edit a note** so that I can correct or update its content.
- As a user, I want to **delete a note** so that I can remove unwanted information.
- As a user, I want my notes to **stay saved** so that they are available after I reopen the app.

---

## 10. Assumptions & Dependencies

- The user's device has an active internet connection.
- A valid Firebase project is configured (`google-services.json` / `GoogleService-Info.plist` / web config).
- Flutter and Dart SDKs are installed for building the project.
- The following packages are declared in `pubspec.yaml`:
  ```yaml
  dependencies:
    flutter:
      sdk: flutter
    firebase_core: ^latest
    cloud_firestore: ^latest
  ```

---

## 11. Acceptance Criteria

The project is considered **complete and correct** when:

- [ ] A user can **create** a note with title and description, and it is saved in Firestore.
- [ ] All notes are **displayed** in a list that updates in real time.
- [ ] A user can **edit** an existing note and the change persists.
- [ ] A user can **delete** a note with confirmation.
- [ ] Empty title is **validated** and rejected.
- [ ] The app handles **loading** and **empty** states.
- [ ] The app shows appropriate **success/error** messages.
- [ ] Data **persists** across app restarts (verified via Firestore console).
- [ ] Source code is pushed to a **public GitHub repository**.

---

## 12. Deliverables

The final submission should include:
- Fully functional Flutter application with all four CRUD features.
- Firebase Cloud Firestore integration.
- Source code in a **public GitHub repository**.
- `README.md` with setup and run instructions.
- Screenshots or a short demo of the working app.

---

## 13. Future Enhancements
- User authentication (per-user notes with Firebase Auth).
- Search and filter notes.
- Sort notes by date and pin/archive.
- Categories / tags and color labels.
- Rich text, images, and attachments.
- Dark mode and theming.
- Offline-first sync with conflict handling.

---

## 14. Appendix

### 14.1 Sample `Note` Model (Reference)
```dart
class Note {
  final String id;
  final String title;
  final String description;
  final Timestamp? createdAt;

  Note({
    required this.id,
    required this.title,
    required this.description,
    this.createdAt,
  });

  factory Note.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Note(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
```

### 14.2 Sample `NoteService` (Reference)
```dart
class NoteService {
  final _notes = FirebaseFirestore.instance.collection('notes');

  Future<void> addNote(String title, String description) => _notes.add({
        'title': title,
        'description': description,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Stream<QuerySnapshot> getNotes() =>
      _notes.orderBy('createdAt', descending: true).snapshots();

  Future<void> updateNote(String id, String title, String description) =>
      _notes.doc(id).update({
        'title': title,
        'description': description,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteNote(String id) => _notes.doc(id).delete();
}
```

### 14.3 Submission Checklist
| Item | Done |
|------|------|
| Flutter project builds and runs | ☐ |
| Firebase configured (`firebase_core` initialized) | ☐ |
| All 4 CRUD features working | ☐ |
| Validation, loading & empty states handled | ☐ |
| Code committed and pushed to GitHub | ☐ |
| Repository set to **public** | ☐ |
| `README.md` with setup instructions | ☐ |
| GitHub link submitted | ☐ |

---

*End of Document — Software Requirements Specification v1.0*
