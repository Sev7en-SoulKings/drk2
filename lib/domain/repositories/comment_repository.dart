import '../entities/comment.dart';

abstract class CommentRepository {
  Future<List<Comment>> getCommentsByReport(String reportId);
  Future<Comment> createComment(Comment comment);
  Future<void> deleteComment(String commentId);
  Stream<List<Comment>> watchCommentsByReport(String reportId);
}

