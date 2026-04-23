import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/entities/comment.dart';

class FirebaseCommentDataSource {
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

  Future<List<Comment>> getCommentsByReport(String reportId) async {
    if (Firebase.apps.isEmpty) return [];
    final snapshot = await firestore
        .collection('comments')
        .where('reportId', isEqualTo: reportId)
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => Comment.fromMap({
              'id': doc.id,
              ...doc.data(),
            }))
        .toList();
  }

  Future<Comment> createComment(Comment comment) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }
    final docRef = firestore.collection('comments').doc();
    final commentWithId = comment.copyWith(id: docRef.id);

    await docRef.set(commentWithId.toMap());

    return commentWithId;
  }

  Future<void> deleteComment(String commentId) async {
    if (Firebase.apps.isEmpty) return;
    await firestore.collection('comments').doc(commentId).delete();
  }

  Stream<List<Comment>> watchCommentsByReport(String reportId) {
    if (Firebase.apps.isEmpty) return Stream.value([]);
    return firestore
        .collection('comments')
        .where('reportId', isEqualTo: reportId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Comment.fromMap({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList());
  }
}

