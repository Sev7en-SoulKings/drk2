import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../presentation/providers/report_provider.dart';
import '../../widgets/report_card.dart';
import '../../widgets/report_detail_dialog.dart';

class ManagerDashboardPage extends ConsumerWidget {
  const ManagerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final reportsAsync = ref.watch(allReportsProvider);

    if (user == null || user.role != UserRole.manager) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manager Dashboard'),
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
      body: reportsAsync.when(
        data: (reports) {
          final reportsWithComments = reports
              .where((r) => r.managerComment != null && r.managerComment!.isNotEmpty)
              .toList();
          final reportsWithoutComments = reports
              .where((r) => r.managerComment == null || r.managerComment!.isEmpty)
              .toList();
          final reportsWithEmailSent = reports
              .where((r) => r.managerEmailSent)
              .length;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(allReportsProvider);
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DashboardStats(
                    totalReports: reports.length,
                    withComments: reportsWithComments.length,
                    withoutComments: reportsWithoutComments.length,
                    emailsSent: reportsWithEmailSent,
                  ),
                  const SizedBox(height: 24),
                  _ReportsChart(
                    withComments: reportsWithComments.length,
                    withoutComments: reportsWithoutComments.length,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Reports Needing Review',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (reportsWithoutComments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('No reports need review'),
                      ),
                    )
                  else
                    ...reportsWithoutComments.map((report) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () {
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
                        )),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }
}

class _DashboardStats extends StatelessWidget {
  final int totalReports;
  final int withComments;
  final int withoutComments;
  final int emailsSent;

  const _DashboardStats({
    required this.totalReports,
    required this.withComments,
    required this.withoutComments,
    required this.emailsSent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Total',
            value: totalReports.toString(),
            icon: Icons.description,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'With Comments',
            value: withComments.toString(),
            icon: Icons.comment,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Needs Review',
            value: withoutComments.toString(),
            icon: Icons.pending,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Emails Sent',
            value: emailsSent.toString(),
            icon: Icons.email,
            color: Colors.purple,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsChart extends StatelessWidget {
  final int withComments;
  final int withoutComments;

  const _ReportsChart({
    required this.withComments,
    required this.withoutComments,
  });

  @override
  Widget build(BuildContext context) {
    final total = withComments + withoutComments;
    if (total == 0) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No data to display')),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reports Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: withComments.toDouble(),
                      title: '${((withComments / total) * 100).toStringAsFixed(1)}%',
                      color: Colors.green,
                      radius: 80,
                    ),
                    PieChartSectionData(
                      value: withoutComments.toDouble(),
                      title: '${((withoutComments / total) * 100).toStringAsFixed(1)}%',
                      color: Colors.orange,
                      radius: 80,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _LegendItem(color: Colors.green, label: 'With Comments'),
                _LegendItem(color: Colors.orange, label: 'Needs Review'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}
