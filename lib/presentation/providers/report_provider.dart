import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../../data/repositories/report_repository_impl.dart';
import '../../data/datasources/native_report_datasource.dart';
import 'auth_provider.dart';

final reportDataSourceProvider = Provider<NativeReportDataSource>((ref) {
  return NativeReportDataSource();
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepositoryImpl(ref.watch(reportDataSourceProvider));
});

/// Reports submitted by the currently logged-in employee (non-stream, one-shot).
final myReportsProvider = FutureProvider<List<Report>>((ref) async {
  final authState = ref.watch(authNotifierProvider);
  final user = authState.valueOrNull;

  // If no user or not an employee, return empty list instead of null.
  if (user == null) {
    return <Report>[];
  }

  final repository = ref.watch(reportRepositoryProvider);
  // Include expired so history is complete; filtering happens in memory.
  final allForEmployee =
      await repository.getReportsByEmployee(user.uid, user.email, true);

  // Ensure we only return reports actually submitted by this employee
  // (and not reports merely assigned to them).
  return allForEmployee
      .where((r) => r.submittedBy.uid == user.uid)
      .toList();
});

final reportsByEmployeeProvider = StreamProvider.family<List<Report>, Map<String, dynamic>>(
  (ref, params) {
    final repository = ref.watch(reportRepositoryProvider);
    final includeExpired = params['includeExpired'] as bool? ?? false;
    return repository.watchReportsByEmployee(
      params['uid'] as String,
      params['email'] as String?,
      includeExpired,
    );
  },
);

final allReportsProvider = StreamProvider<List<Report>>((ref) {
  final repository = ref.watch(reportRepositoryProvider);
  return repository.watchAllReports();
});

class ReportNotifier extends StateNotifier<AsyncValue<void>> {
  final ReportRepository _repository;

  ReportNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<Report> createReport(Report report) async {
    state = const AsyncValue.loading();
    try {
      final createdReport = await _repository.createReport(report);
      state = const AsyncValue.data(null);
      return createdReport;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<Report> updateReport(Report report) async {
    state = const AsyncValue.loading();
    try {
      final updatedReport = await _repository.updateReport(report);
      state = const AsyncValue.data(null);
      return updatedReport;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteReport(String reportId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteReport(reportId);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}

final reportNotifierProvider =
    StateNotifierProvider<ReportNotifier, AsyncValue<void>>((ref) {
  return ReportNotifier(ref.watch(reportRepositoryProvider));
});
