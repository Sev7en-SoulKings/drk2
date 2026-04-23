import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/native_report_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  final NativeReportDataSource _dataSource;

  ReportRepositoryImpl(this._dataSource);

  @override
  Future<List<Report>> getReportsByEmployee(
    String employeeUid, [
    String? employeeEmail,
    bool includeExpired = false,
  ]) {
    return _dataSource.getReportsByEmployee(employeeUid, employeeEmail, includeExpired);
  }

  @override
  Future<List<Report>> getAllReports() {
    return _dataSource.getAllReports();
  }

  @override
  Future<Report> createReport(Report report) {
    return _dataSource.createReport(report);
  }

  @override
  Future<Report> updateReport(Report report) {
    return _dataSource.updateReport(report);
  }

  @override
  Future<void> deleteReport(String reportId) {
    return _dataSource.deleteReport(reportId);
  }

  @override
  Future<Report?> getReportById(String reportId) {
    return _dataSource.getReportById(reportId, includeExpired: true);
  }

  @override
  Stream<List<Report>> watchReportsByEmployee(
    String employeeUid, [
    String? employeeEmail,
    bool includeExpired = false,
  ]) {
    return _dataSource.watchReportsByEmployee(employeeUid, employeeEmail, includeExpired);
  }

  @override
  Stream<List<Report>> watchAllReports() {
    return _dataSource.watchAllReports();
  }
}
