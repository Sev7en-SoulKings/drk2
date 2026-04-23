import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';
import '../../data/repositories/comment_repository_impl.dart';
import '../../data/datasources/firebase_comment_datasource.dart';

final commentDataSourceProvider = Provider<FirebaseCommentDataSource>((ref) {
  return FirebaseCommentDataSource();
});

final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  return CommentRepositoryImpl(ref.watch(commentDataSourceProvider));
});

final commentsByReportProvider = StreamProvider.family<List<Comment>, String>(
  (ref, reportId) {
    final repository = ref.watch(commentRepositoryProvider);
    return repository.watchCommentsByReport(reportId);
  },
);

class CommentNotifier extends StateNotifier<AsyncValue<void>> {
  final CommentRepository _repository;

  CommentNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<Comment> createComment(Comment comment) async {
    state = const AsyncValue.loading();
    try {
      final createdComment = await _repository.createComment(comment);
      state = const AsyncValue.data(null);
      return createdComment;
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteComment(String commentId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteComment(commentId);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}

final commentNotifierProvider =
    StateNotifierProvider<CommentNotifier, AsyncValue<void>>((ref) {
  return CommentNotifier(ref.watch(commentRepositoryProvider));
});

