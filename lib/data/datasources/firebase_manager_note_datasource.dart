import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/entities/manager_note.dart';

class FirebaseManagerNoteDataSource {
  FirebaseFirestore? _firestore;

  FirebaseFirestore get firestore {
    if (_firestore == null) {
      if (Firebase.apps.isEmpty) {
        throw Exception('Firebase not initialized');
      }
      _firestore = FirebaseFirestore.instance;
    }
    return _firestore!;
  }

  Future<List<ManagerNote>> getAllNotes() async {
    if (Firebase.apps.isEmpty) return [];
    final snapshot = await firestore
        .collection('manager_notes')
        .orderBy('sentAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => ManagerNote.fromMap({
              'id': doc.id,
              ...doc.data(),
            }))
        .toList();
  }

  Future<ManagerNote> createNote(ManagerNote note) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }
    final docRef = firestore.collection('manager_notes').doc();
    final noteWithId = note.copyWith(id: docRef.id);

    await docRef.set(noteWithId.toMap());

    return noteWithId;
  }

  Future<void> deleteNote(String noteId) async {
    if (Firebase.apps.isEmpty) return;
    await firestore.collection('manager_notes').doc(noteId).delete();
  }

  Stream<List<ManagerNote>> watchAllNotes() {
    if (Firebase.apps.isEmpty) return Stream.value([]);
    return firestore
        .collection('manager_notes')
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ManagerNote.fromMap({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList());
  }
}

