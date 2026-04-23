import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/user.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/comment_provider.dart';
import '../../presentation/providers/report_provider.dart';

class ReportCommentsDialog extends ConsumerWidget {
  final Report report;

  const ReportCommentsDialog({super.key, required this.report});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.valueOrNull;

    final commentsAsync = ref.watch(commentsByReportProvider(report.reportId));

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Report #${report.reportId.length >= 8 ? report.reportId.substring(0, 8) : report.reportId}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Submitted: ${DateFormat('MMM dd, yyyy').format(report.submittedAt)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Manager Comments',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: commentsAsync.when(
                data: (comments) {
                  final visibleComments = comments.where((c) {
                    if (!c.isManagerOnly) return true;
                    return user?.role == UserRole.manager;
                  }).toList();

                  if (visibleComments.isEmpty &&
                      (report.managerComment == null ||
                          report.managerComment!.isEmpty)) {
                    return const Center(
                      child: Text('No comments from manager yet.'),
                    );
                  }

                  return ListView(
                    children: [
                      if (report.managerComment != null &&
                          report.managerComment!.isNotEmpty)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.comment),
                            title: const Text('Latest Manager Note'),
                            subtitle: Text(report.managerComment!),
                          ),
                        ),
                      ...visibleComments.map(
                        (comment) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.comment),
                            title: Text(comment.authorEmail),
                            subtitle: Text(comment.content),
                            trailing: Text(
                              DateFormat('MMM dd, HH:mm')
                                  .format(comment.createdAt),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading comments: $error'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push(
                        AppConstants.employeeNewReportRoute,
                        extra: report,
                      );
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Report'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final updated = report.copyWith(
                          managerComment: null,
                          commentReviewedByEmployee: true,
                          assignedToEmail: null,
                          assignedByEmail: null,
                        );
                        await ref
                            .read(reportNotifierProvider.notifier)
                            .updateReport(updated);

                        // Refresh views that depend on employee reports.
                        ref.invalidate(myReportsProvider);
                        ref.invalidate(allReportsProvider);

                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Comment marked as checked.'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.check_circle, size: 18),
                    label: const Text('Mark Checked'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

