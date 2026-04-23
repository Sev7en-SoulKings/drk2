import '../../domain/entities/manager_note.dart';
import '../../domain/repositories/manager_note_repository.dart';
import '../datasources/firebase_manager_note_datasource.dart';

class ManagerNoteRepositoryImpl implements ManagerNoteRepository {
  final FirebaseManagerNoteDataSource _dataSource;

  ManagerNoteRepositoryImpl(this._dataSource);

  @override
  Future<List<ManagerNote>> getAllNotes() {
    return _dataSource.getAllNotes();
  }

  @override
  Future<ManagerNote> createNote(ManagerNote note) {
    return _dataSource.createNote(note);
  }

  @override
  Future<void> deleteNote(String noteId) {
    return _dataSource.deleteNote(noteId);
  }

  @override
  Stream<List<ManagerNote>> watchAllNotes() {
    return _dataSource.watchAllNotes();
  }
}

