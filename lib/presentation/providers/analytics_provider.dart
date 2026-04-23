import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/analytics.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../data/datasources/firebase_analytics_datasource.dart';

final analyticsDataSourceProvider = Provider<FirebaseAnalyticsDataSource>((ref) {
  return FirebaseAnalyticsDataSource();
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepositoryImpl(ref.watch(analyticsDataSourceProvider));
});

final analyticsByMonthProvider = StreamProvider.family<List<Analytics>, String>(
  (ref, month) {
    final repository = ref.watch(analyticsRepositoryProvider);
    return repository.watchAnalyticsByMonth(month);
  },
);

final allAnalyticsProvider = StreamProvider<List<Analytics>>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return repository.watchAllAnalytics();
});

class AnalyticsNotifier extends StateNotifier<AsyncValue<void>> {
  final AnalyticsRepository _repository;

  AnalyticsNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<Analytics> createAnalytics(Analytics analytics) async {
    state = const AsyncValue.loading();
    try {
      final created = await _repository.createAnalytics(analytics);
      state = const AsyncValue.data(null);
      return created;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<Analytics> updateAnalytics(Analytics analytics) async {
    state = const AsyncValue.loading();
    try {
      final updated = await _repository.updateAnalytics(analytics);
      state = const AsyncValue.data(null);
      return updated;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}

final analyticsNotifierProvider =
    StateNotifierProvider<AnalyticsNotifier, AsyncValue<void>>((ref) {
  return AnalyticsNotifier(ref.watch(analyticsRepositoryProvider));
});

