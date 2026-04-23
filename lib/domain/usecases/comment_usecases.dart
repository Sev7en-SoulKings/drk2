import '../entities/comment.dart';
import '../repositories/comment_repository.dart';

class CreateCommentUseCase {
  final CommentRepository repository;

  CreateCommentUseCase(this.repository);

  Future<Comment> call(Comment comment) {
    return repository.createComment(comment);
  }
}

class GetCommentsByReportUseCase {
  final CommentRepository repository;

  GetCommentsByReportUseCase(this.repository);

  Future<List<Comment>> call(String reportId) {
    return repository.getCommentsByReport(reportId);
  }
}

class DeleteCommentUseCase {
  final CommentRepository repository;

  DeleteCommentUseCase(this.repository);

  Future<void> call(String commentId) {
    return repository.deleteComment(commentId);
  }
}

