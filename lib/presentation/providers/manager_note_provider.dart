import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/manager_note.dart';
import '../../domain/repositories/manager_note_repository.dart';
import '../../data/repositories/manager_note_repository_impl.dart';
import '../../data/datasources/firebase_manager_note_datasource.dart';

final managerNoteDataSourceProvider = Provider<FirebaseManagerNoteDataSource>((ref) {
  return FirebaseManagerNoteDataSource();
});

final managerNoteRepositoryProvider = Provider<ManagerNoteRepository>((ref) {
  return ManagerNoteRepositoryImpl(ref.watch(managerNoteDataSourceProvider));
});

final allManagerNotesProvider = StreamProvider<List<ManagerNote>>((ref) {
  final repository = ref.watch(managerNoteRepositoryProvider);
  return repository.watchAllNotes();
});

class ManagerNoteNotifier extends StateNotifier<AsyncValue<void>> {
  final ManagerNoteRepository _repository;

  ManagerNoteNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<ManagerNote> createNote(ManagerNote note) async {
    state = const AsyncValue.loading();
    try {
      final createdNote = await _repository.createNote(note);
      state = const AsyncValue.data(null);
      return createdNote;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteNote(String noteId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteNote(noteId);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}

final managerNoteNotifierProvider =
    StateNotifierProvider<ManagerNoteNotifier, AsyncValue<void>>((ref) {
  return ManagerNoteNotifier(ref.watch(managerNoteRepositoryProvider));
});

