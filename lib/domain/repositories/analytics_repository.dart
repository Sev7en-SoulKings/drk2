import '../entities/analytics.dart';

abstract class AnalyticsRepository {
  Future<List<Analytics>> getAnalyticsByMonth(String month);
  Future<List<Analytics>> getAllAnalytics();
  Future<Analytics> createAnalytics(Analytics analytics);
  Future<Analytics> updateAnalytics(Analytics analytics);
  Stream<List<Analytics>> watchAnalyticsByMonth(String month);
  Stream<List<Analytics>> watchAllAnalytics();
}

