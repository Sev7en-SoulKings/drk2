import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/entities/report.dart';
import '../models/report_model.dart';

class FirebaseReportDataSource {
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

  List<Report> _filterExpired(List<Report> reports) {
    return reports.where((report) => !report.isExpired).toList();
  }

  Future<List<Report>> getReportsByEmployee(String employeeUid, String? employeeEmail) async {
    if (Firebase.apps.isEmpty) return [];
    
    // Get reports submitted by employee
    final submittedSnapshot = await firestore
        .collection('reports')
        .where('submittedBy.uid', isEqualTo: employeeUid)
        .orderBy('submittedAt', descending: true)
        .get();

    final submittedReports = submittedSnapshot.docs
        .map((doc) => ReportModel.fromMap({
              'reportId': doc.id,
              ...doc.data(),
            }).toEntity())
        .toList();

    return _filterExpired(submittedReports)
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
  }

  Future<List<Report>> getAllReports() async {
    if (Firebase.apps.isEmpty) return [];
    final snapshot = await firestore
        .collection('reports')
        .orderBy('submittedAt', descending: true)
        .get();

    final reports = snapshot.docs
        .map((doc) => ReportModel.fromMap({
              'reportId': doc.id,
              ...doc.data(),
            }).toEntity())
        .toList();

    return _filterExpired(reports);
  }

  Future<Report> createReport(Report report) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }
    final docRef = firestore.collection('reports').doc();
    final reportModel = ReportModel.fromEntity(report);
    final reportWithId = reportModel.copyWith(reportId: docRef.id);

    await docRef.set(reportWithId.toMap());

    return reportWithId.toEntity();
  }

  Future<Report> updateReport(Report report) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized');
    }
    final reportModel = ReportModel.fromEntity(report);
    await firestore
        .collection('reports')
        .doc(report.reportId)
        .update(reportModel.toMap());

    return report;
  }

  Future<void> deleteReport(String reportId) async {
    if (Firebase.apps.isEmpty) return;
    await firestore.collection('reports').doc(reportId).delete();
  }

  Future<Report?> getReportById(String reportId) async {
    if (Firebase.apps.isEmpty) return null;
    final doc = await firestore.collection('reports').doc(reportId).get();
    if (!doc.exists) return null;

    final report = ReportModel.fromMap({
      'reportId': doc.id,
      ...doc.data()!,
    }).toEntity();

    // Don't return expired reports
    if (report.isExpired) return null;

    return report;
  }

  Stream<List<Report>> watchReportsByEmployee(String employeeUid, String? employeeEmail) {
    if (Firebase.apps.isEmpty) return Stream.value([]);
    
    // Watch submitted reports for this employee only
    final submittedStream = firestore
        .collection('reports')
        .where('submittedBy.uid', isEqualTo: employeeUid)
        .orderBy('submittedAt', descending: true)
        .snapshots();

    return submittedStream.map((snapshot) {
      final reports = snapshot.docs
          .map((doc) => ReportModel.fromMap({
                'reportId': doc.id,
                ...doc.data(),
              }).toEntity())
          .toList();
      final filtered = _filterExpired(reports);
      filtered.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      return filtered;
    });
  }

  Stream<List<Report>> watchAllReports() {
    if (Firebase.apps.isEmpty) return Stream.value([]);
    return firestore
        .collection('reports')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final reports = snapshot.docs
          .map((doc) => ReportModel.fromMap({
                'reportId': doc.id,
                ...doc.data(),
              }).toEntity())
          .toList();
      return _filterExpired(reports);
    });
  }
}
