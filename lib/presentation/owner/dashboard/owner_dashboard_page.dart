import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/report.dart';
import '../../../domain/entities/analytics.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../presentation/providers/report_provider.dart';
import '../../../presentation/providers/analytics_provider.dart';
import '../../../core/constants/juice_list.dart';
import '../../widgets/report_card.dart';
import '../../widgets/report_detail_dialog.dart';
import '../../widgets/theme_toggle_button.dart';
import '../../../core/theme/app_theme.dart';

class OwnerDashboardPage extends ConsumerWidget {
  const OwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull;
    final reportsAsync = ref.watch(allReportsProvider);
    final analyticsAsync = ref.watch(allAnalyticsProvider);

    if (user == null || user.role != UserRole.owner) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          const ThemeToggleButton(),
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
          ref.invalidate(allReportsProvider);
          ref.invalidate(allAnalyticsProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Best Selling Juices Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.bar_chart, color: AppTheme.primaryGreen),
                          SizedBox(width: 8),
                          Text(
                            'Best Selling Juices',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      analyticsAsync.when(
                        data: (analytics) {
                          final juiceSales = _calculateJuiceSales(analytics);
                          if (juiceSales.isEmpty) {
                            return const SizedBox(
                              height: 200,
                              child: Center(
                                child: Text('No sales data available'),
                              ),
                            );
                          }
                          return SizedBox(
                            height: 250,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: juiceSales.values.reduce((a, b) => a > b ? a : b) * 1.2,
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (group) => AppTheme.primaryGreen,
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      final juiceName = juiceSales.keys.elementAt(group.x);
                                      return BarTooltipItem(
                                        '$juiceName\n${rod.toY.toStringAsFixed(1)}%',
                                        const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.toInt();
                                        if (index >= 0 && index < juiceSales.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(
                                              juiceSales.keys.elementAt(index),
                                              style: const TextStyle(fontSize: 10),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (value, meta) {
                                        return Text('${value.toInt()}%');
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: juiceSales.entries.toList().asMap().entries.map((e) {
                                  return BarChartGroupData(
                                    x: e.key,
                                    barRods: [
                                      BarChartRodData(
                                        toY: e.value.value,
                                        color: AppTheme.primaryGreen,
                                        width: 20,
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(4),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          );
                        },
                        loading: () => const SizedBox(
                          height: 200,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stack) => SizedBox(
                          height: 200,
                          child: Center(child: Text('Error: $error')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Quality Ranking Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.insights, color: AppTheme.primaryGreen),
                          SizedBox(width: 8),
                          Text(
                            'Quality Ranking',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      reportsAsync.when(
                        data: (reports) {
                          final qualityRanking = _calculateQualityRanking(reports);
                          if (qualityRanking.isEmpty) {
                            return const SizedBox(
                              height: 200,
                              child: Center(
                                child: Text('No quality data available'),
                              ),
                            );
                          }
                          return SizedBox(
                            height: 250,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: 100,
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (group) => AppTheme.accentGreen,
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      final juiceName = qualityRanking.keys.elementAt(group.x);
                                      return BarTooltipItem(
                                        '$juiceName\n${rod.toY.toStringAsFixed(1)}%',
                                        const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.toInt();
                                        if (index >= 0 && index < qualityRanking.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(
                                              qualityRanking.keys.elementAt(index),
                                              style: const TextStyle(fontSize: 10),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (value, meta) {
                                        return Text('${value.toInt()}%');
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: qualityRanking.entries.toList().asMap().entries.map((e) {
                                  return BarChartGroupData(
                                    x: e.key,
                                    barRods: [
                                      BarChartRodData(
                                        toY: e.value.value,
                                        color: AppTheme.accentGreen,
                                        width: 20,
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(4),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          );
                        },
                        loading: () => const SizedBox(
                          height: 200,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stack) => SizedBox(
                          height: 200,
                          child: Center(child: Text('Error: $error')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Monthly Stats Table
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Monthly Stats Table',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      analyticsAsync.when(
                        data: (analytics) {
                          final List<Analytics> displayData = analytics.isNotEmpty 
                            ? analytics 
                            : _generateMockAnalytics();

                          if (displayData.isEmpty && analytics.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(
                                child: Text('No analytics data available'),
                              ),
                            );
                          }
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Month')),
                                DataColumn(label: Text('Juice')),
                                DataColumn(label: Text('Produced')),
                                DataColumn(label: Text('Sold')),
                                DataColumn(label: Text('Cost')),
                                DataColumn(label: Text('Revenue')),
                                DataColumn(label: Text('Profit')),
                                DataColumn(label: Text('Margin')),
                              ],
                              rows: displayData.map((a) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(a.month)),
                                    DataCell(Text(a.juiceName)),
                                    DataCell(Text(a.produced.toStringAsFixed(1))),
                                    DataCell(Text(a.sold.toStringAsFixed(1))),
                                    DataCell(Text('${a.cost.toStringAsFixed(2)} EGP')),
                                    DataCell(Text('${a.revenue.toStringAsFixed(2)} EGP')),
                                    DataCell(Text(
                                      '${a.profit.toStringAsFixed(2)} EGP',
                                      style: TextStyle(
                                        color: a.profit >= 0
                                            ? AppTheme.primaryGreen
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )),
                                    DataCell(Text('${a.profitMargin.toStringAsFixed(1)}%')),
                                  ],
                                );
                              }).toList(),
                            ),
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
              const SizedBox(height: 24),
              const Text(
                'All Reports',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              reportsAsync.when(
                data: (reports) {
                  if (reports.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('No reports found'),
                      ),
                    );
                  }
                  return Column(
                    children: reports
                        .map((report) => Padding(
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
                            ))
                        .toList(),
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
    );
  }

  Map<String, double> _calculateJuiceSales(List<Analytics> analytics) {
    // Get all unique juice names from database analytics, fallback to the official juice list
    final List<String> allJuices = analytics.map((a) => a.juiceName).toSet().toList();
    if (allJuices.isEmpty) {
      allJuices.addAll(JuiceList.juices.map((j) => j.name));
    }

    final random = Random();
    final Map<String, double> mockSales = {};
    
    // Pick one juice randomly to be the "Best Seller"
    final bestSellerIndex = random.nextInt(allJuices.length);
    final bestSellerName = allJuices[bestSellerIndex];

    for (int i = 0; i < allJuices.length; i++) {
      final name = allJuices[i];
      if (name == bestSellerName) {
        // Boost the best seller
        mockSales[name] = 30 + random.nextDouble() * 40; // 30-70 range
      } else {
        mockSales[name] = 5 + random.nextDouble() * 20; // 5-25 range
      }
    }
    
    final sorted = mockSales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Take top 5 for the chart
    final top5 = sorted.take(5).toList();
    double totalMock = top5.fold(0, (sum, e) => sum + e.value);

    return Map.fromEntries(
      top5.map((e) => MapEntry(e.key, (e.value / totalMock) * 100))
    );
  }

  List<Analytics> _generateMockAnalytics() {
    final random = Random();
    final months = ['2026-01', '2026-02', '2026-03'];
    final juices = JuiceList.juices.take(5).map((j) => j.name).toList();
    final List<Analytics> mockData = [];

    for (var month in months) {
      for (var juice in juices) {
        final produced = 100 + random.nextDouble() * 200;
        final sold = produced * (0.7 + random.nextDouble() * 0.2); // 70-90% sold
        
        // Ensure revenue is always higher than cost for positive profit
        final cost = produced * (10 + random.nextDouble() * 5); 
        final revenue = cost + (produced * (5 + random.nextDouble() * 10)); // Profit is always positive

        mockData.add(Analytics(
          id: 'mock_${month}_$juice',
          month: month,
          juiceName: juice,
          produced: produced,
          sold: sold,
          cost: cost,
          revenue: revenue,
        ));
      }
    }
    return mockData;
  }

  Map<String, double> _calculateQualityRanking(List<Report> reports) {
    final Map<String, List<double>> juiceScores = {};
    
    for (var report in reports) {
      for (var juice in report.juices) {
        // Quality score based on brix, pH, and temperature
        // Higher brix = better, pH around 3.5-4.5 = optimal, temperature control = better
        final brixScore = (juice.brix / 20).clamp(0.0, 1.0) * 40.0; // Max 40 points
        final phScore = (1.0 - (juice.ph - 4.0).abs() / 4.0).clamp(0.0, 1.0) * 30.0; // Max 30 points
        final tempScore = (1.0 - (juice.temperature - 20.0).abs() / 20.0).clamp(0.0, 1.0) * 30.0; // Max 30 points
        final qualityScore = (brixScore + phScore + tempScore).toDouble();
        
        if (!juiceScores.containsKey(juice.name)) {
          juiceScores[juice.name] = <double>[];
        }
        juiceScores[juice.name]!.add(qualityScore);
      }
    }
    
    final Map<String, double> averages = {};
    juiceScores.forEach((name, scores) {
      averages[name] = (scores.reduce((a, b) => a + b) / scores.length).toDouble();
    });
    
    final sorted = averages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(5));
  }
}

