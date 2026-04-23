import '../entities/manager_note.dart';

abstract class ManagerNoteRepository {
  Future<List<ManagerNote>> getAllNotes();
  Future<ManagerNote> createNote(ManagerNote note);
  Future<void> deleteNote(String noteId);
  Stream<List<ManagerNote>> watchAllNotes();
}

