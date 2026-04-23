import '../entities/report.dart';

abstract class ReportRepository {
  // Get reports - auto-filter expired ones
  Future<List<Report>> getReportsByEmployee(
    String employeeUid, [
    String? employeeEmail,
    bool includeExpired = false,
  ]);
  Future<List<Report>> getAllReports();
  Future<Report> createReport(Report report);
  Future<Report> updateReport(Report report);
  Future<void> deleteReport(String reportId);
  Future<Report?> getReportById(String reportId);
  Stream<List<Report>> watchReportsByEmployee(
    String employeeUid, [
    String? employeeEmail,
    bool includeExpired = false,
  ]);
  Stream<List<Report>> watchAllReports();
}
