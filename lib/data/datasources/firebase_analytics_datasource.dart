import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/entities/analytics.dart';

class FirebaseAnalyticsDataSource {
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

  Future<List<Analytics>> getAnalyticsByMonth(String month) async {
    if (Firebase.apps.isEmpty) return [];
    final snapshot = await firestore
        .collection('analytics')
        .where('month', isEqualTo: month)
        .get();

    return snapshot.docs
        .map((doc) => Analytics.fromMap({
              'id': doc.id,
              ...doc.data(),
            }))
        .toList();
  }

  Future<List<Analytics>> getAllAnalytics() async {
    if (Firebase.apps.isEmpty) return [];
    final snapshot = await firestore
        .collection('analytics')
        .orderBy('month', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Analytics.fromMap({
              'id': doc.id,
              ...doc.data(),
            }))
        .toList();
  }

  Future<Analytics> createAnalytics(Analytics analytics) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }
    final docRef = firestore.collection('analytics').doc();
    final analyticsWithId = analytics.copyWith(id: docRef.id);

    await docRef.set(analyticsWithId.toMap());

    return analyticsWithId;
  }

  Future<Analytics> updateAnalytics(Analytics analytics) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }
    await firestore
        .collection('analytics')
        .doc(analytics.id)
        .update(analytics.toMap());

    return analytics;
  }

  Stream<List<Analytics>> watchAnalyticsByMonth(String month) {
    if (Firebase.apps.isEmpty) return Stream.value([]);
    return firestore
        .collection('analytics')
        .where('month', isEqualTo: month)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Analytics.fromMap({
                  'id': doc.id,
                  ...doc.data(),
            }))
            .toList());
  }

  Stream<List<Analytics>> watchAllAnalytics() {
    if (Firebase.apps.isEmpty) return Stream.value([]);
    return firestore
        .collection('analytics')
        .orderBy('month', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Analytics.fromMap({
                  'id': doc.id,
                  ...doc.data(),
            }))
            .toList());
  }
}

