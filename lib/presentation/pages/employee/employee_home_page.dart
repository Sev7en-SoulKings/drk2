import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../presentation/providers/report_provider.dart';
import '../../widgets/profile_card.dart';
import '../../widgets/report_card.dart';
import '../../widgets/report_detail_dialog.dart';
import '../../widgets/last_report_card.dart';

class EmployeeHomePage extends ConsumerWidget {
  const EmployeeHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.valueOrNull;

    if (user == null || user.role != UserRole.employee) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final reportsAsync = ref.watch(reportsByEmployeeProvider({
      'uid': user.uid,
      'email': user.email,
      'includeExpired': true, // Show all reports including expired ones
    }));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) {
                context.go(AppConstants.loginRoute);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(reportsByEmployeeProvider({
            'uid': user.uid,
            'email': user.email,
            'includeExpired': true,
          }));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileCard(user: user),
              const SizedBox(height: 24),
              reportsAsync.when(
                data: (reports) {
                  // Show last submitted report if available
                  if (reports.isNotEmpty) {
                    // Get reports submitted by this employee (not assigned)
                    final submittedReports = reports
                        .where((r) => r.submittedBy.uid == user.uid)
                        .toList();
                    
                    if (submittedReports.isNotEmpty) {
                      final lastReport = submittedReports.first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LastReportCard(
                            report: lastReport,
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => ReportDetailDialog(
                                  report: lastReport,
                                  userRole: user.role,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'My Reports',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  context.push(AppConstants.employeeNewReportRoute);
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('New Report'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Column(
                            children: reports
                                .map((report) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: InkWell(
                                        onTap: () {
                                          // Show report details
                                          showDialog(
                                            context: context,
                                            builder: (context) => ReportDetailDialog(
                                              report: report,
                                              userRole: user.role,
                                            ),
                                          );
                                        },
                                        child: ReportCard(report: report),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      );
                    }
                  }
                  
                  // No reports submitted by employee
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'My Reports',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              context.push(AppConstants.employeeNewReportRoute);
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('New Report'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (reports.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'No reports found. Create your first report!',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        )
                      else
                        Column(
                          children: reports
                              .map((report) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: InkWell(
                                      onTap: () {
                                        // Show report details
                                        showDialog(
                                          context: context,
                                          builder: (context) => ReportDetailDialog(
                                            report: report,
                                            userRole: user.role,
                                          ),
                                        );
                                      },
                                      child: ReportCard(report: report),
                                    ),
                                  ))
                              .toList(),
                        ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error: $error'),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(AppConstants.employeeNewReportRoute);
        },
        icon: const Icon(Icons.add),
        label: const Text('New Report'),
      ),
    );
  }
}

