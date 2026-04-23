import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/report.dart';

class NativeReportDataSource {
  static final List<Report> _reports = [];
  static final _reportsController = StreamController<List<Report>>.broadcast();
  static bool _initialized = false;

  // Initialize and load reports from SharedPreferences
  Future<void> _initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final reportsJson = prefs.getString('reports');

      if (reportsJson != null) {
        final reportsList = jsonDecode(reportsJson) as List;
        _reports.clear();
        for (var reportMap in reportsList) {
          try {
            final report = Report.fromMap(reportMap as Map<String, dynamic>);
            // Load all reports (including expired) - filtering happens when retrieving
            _reports.add(report);
          } catch (e) {
            // Skip invalid reports
            continue;
          }
        }
        _notifyListeners();
      }
    } catch (e) {
      // If loading fails, start with empty data
      _reports.clear();
    }
  }

  // Save reports to SharedPreferences
  Future<void> _saveReports() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reportsList = _reports.map((report) => report.toMap()).toList();
      await prefs.setString('reports', jsonEncode(reportsList));
    } catch (e) {
      // Silently fail
    }
  }

  void _notifyListeners() {
    _reportsController.add(_reports);
  }

  List<Report> _getFilteredReports({bool includeExpired = false}) {
    if (includeExpired) {
      return List<Report>.from(_reports);
    }
    return _reports.where((report) => !report.isExpired).toList();
  }

  Future<List<Report>> getReportsByEmployee(String employeeUid, [String? employeeEmail, bool includeExpired = false]) async {
    await _initialize();
    final filtered = _getFilteredReports(includeExpired: includeExpired);

    // Only reports actually submitted by this employee
    final result = filtered
        .where((report) => report.submittedBy.uid == employeeUid)
        .toList();
    result.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return result;
  }

  Future<List<Report>> getAllReports({bool includeExpired = false}) async {
    await _initialize();
    final filtered = _getFilteredReports(includeExpired: includeExpired);
    filtered.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return filtered;
  }

  Future<Report> createReport(Report report) async {
    await _initialize();
    
    // Generate unique ID if not provided
    final reportId = report.reportId.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString() +
            report.submittedBy.uid.hashCode.toString()
        : report.reportId;

    final newReport = report.copyWith(reportId: reportId);
    _reports.add(newReport);
    await _saveReports();
    _notifyListeners();

    return newReport;
  }

  Future<Report> updateReport(Report report) async {
    await _initialize();
    
    final index = _reports.indexWhere((r) => r.reportId == report.reportId);
    if (index == -1) {
      throw Exception('Report not found');
    }

    _reports[index] = report;
    await _saveReports();
    _notifyListeners();

    return report;
  }

  Future<void> deleteReport(String reportId) async {
    await _initialize();
    
    _reports.removeWhere((r) => r.reportId == reportId);
    await _saveReports();
    _notifyListeners();
  }

  Future<Report?> getReportById(String reportId, {bool includeExpired = false}) async {
    await _initialize();
    
    try {
      final report = _reports.firstWhere((r) => r.reportId == reportId);
      if (!includeExpired && report.isExpired) return null;
      return report;
    } catch (e) {
      return null;
    }
  }

  Stream<List<Report>> watchReportsByEmployee(String employeeUid, [String? employeeEmail, bool includeExpired = false]) {
    // Create a stream that emits initial value and then updates
    return Stream.multi((controller) {
      _initialize().then((_) {
        // Emit initial value
        final filtered = _getFilteredReports(includeExpired: includeExpired);
        final result = filtered
            .where((report) => report.submittedBy.uid == employeeUid)
            .toList();
        result.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
        controller.add(result);

        // Listen to updates
        final subscription = _reportsController.stream.listen(
          (allReports) {
            final filtered = _getFilteredReports(includeExpired: includeExpired);
            final result = filtered
                .where((report) => report.submittedBy.uid == employeeUid)
                .toList();
            result.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
            controller.add(result);
          },
          onError: (error) => controller.addError(error),
          onDone: () => controller.close(),
        );

        controller.onCancel = () {
          subscription.cancel();
        };
      });
    });
  }

  Stream<List<Report>> watchAllReports({bool includeExpired = false}) {
    return Stream.multi((controller) {
      _initialize().then((_) {
        // Emit initial value
        final filtered = _getFilteredReports(includeExpired: includeExpired);
        filtered.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
        controller.add(filtered);

        // Listen to updates
        final subscription = _reportsController.stream.listen(
          (reports) {
            final filtered = _getFilteredReports(includeExpired: includeExpired);
            final sorted = List<Report>.from(filtered)
              ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
            controller.add(sorted);
          },
          onError: (error) => controller.addError(error),
          onDone: () => controller.close(),
        );

        controller.onCancel = () {
          subscription.cancel();
        };
      });
    });
  }
}

