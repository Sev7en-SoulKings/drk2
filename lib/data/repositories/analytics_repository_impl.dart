import '../../domain/entities/analytics.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/firebase_analytics_datasource.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final FirebaseAnalyticsDataSource _dataSource;

  AnalyticsRepositoryImpl(this._dataSource);

  @override
  Future<List<Analytics>> getAnalyticsByMonth(String month) {
    return _dataSource.getAnalyticsByMonth(month);
  }

  @override
  Future<List<Analytics>> getAllAnalytics() {
    return _dataSource.getAllAnalytics();
  }

  @override
  Future<Analytics> createAnalytics(Analytics analytics) {
    return _dataSource.createAnalytics(analytics);
  }

  @override
  Future<Analytics> updateAnalytics(Analytics analytics) {
    return _dataSource.updateAnalytics(analytics);
  }

  @override
  Stream<List<Analytics>> watchAnalyticsByMonth(String month) {
    return _dataSource.watchAnalyticsByMonth(month);
  }

  @override
  Stream<List<Analytics>> watchAllAnalytics() {
    return _dataSource.watchAllAnalytics();
  }
}

