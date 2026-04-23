import '../entities/report.dart';
import '../repositories/report_repository.dart';

class CreateReportUseCase {
  final ReportRepository repository;

  CreateReportUseCase(this.repository);

  Future<Report> call(Report report) {
    return repository.createReport(report);
  }
}

class GetReportsByEmployeeUseCase {
  final ReportRepository repository;

  GetReportsByEmployeeUseCase(this.repository);

  Future<List<Report>> call(String employeeId) {
    return repository.getReportsByEmployee(employeeId);
  }
}

class GetAllReportsUseCase {
  final ReportRepository repository;

  GetAllReportsUseCase(this.repository);

  Future<List<Report>> call() {
    return repository.getAllReports();
  }
}

class UpdateReportUseCase {
  final ReportRepository repository;

  UpdateReportUseCase(this.repository);

  Future<Report> call(Report report) {
    return repository.updateReport(report);
  }
}

class DeleteReportUseCase {
  final ReportRepository repository;

  DeleteReportUseCase(this.repository);

  Future<void> call(String reportId) {
    return repository.deleteReport(reportId);
  }
}

