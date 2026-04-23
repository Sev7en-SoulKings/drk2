import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasources/firebase_comment_datasource.dart';

class CommentRepositoryImpl implements CommentRepository {
  final FirebaseCommentDataSource _dataSource;

  CommentRepositoryImpl(this._dataSource);

  @override
  Future<List<Comment>> getCommentsByReport(String reportId) {
    return _dataSource.getCommentsByReport(reportId);
  }

  @override
  Future<Comment> createComment(Comment comment) {
    return _dataSource.createComment(comment);
  }

  @override
  Future<void> deleteComment(String commentId) {
    return _dataSource.deleteComment(commentId);
  }

  @override
  Stream<List<Comment>> watchCommentsByReport(String reportId) {
    return _dataSource.watchCommentsByReport(reportId);
  }
}

