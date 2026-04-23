import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/theme_toggle_button.dart';

class HRDashboardPage extends ConsumerStatefulWidget {
  const HRDashboardPage({super.key});

  @override
  ConsumerState<HRDashboardPage> createState() => _HRDashboardPageState();
}

class _HRDashboardPageState extends ConsumerState<HRDashboardPage> {
  final Set<String> _selectedUserIds = {};

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);
    final todayLoginsAsync = ref.watch(todayLoginsProvider);
    final attendanceAsync = ref.watch(allAttendanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HR Management Dashboard'),
        actions: [
          // Today's Logins Notification Note
          todayLoginsAsync.when(
            data: (logins) {
              final staffLogins = logins.where((u) => 
                u.role == UserRole.employee || 
                u.role == UserRole.manager || 
                u.role == UserRole.owner
              ).toList();
              
              return _NotificationBadge(logins: staffLogins);
            },
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          
          // Monthly Logins Count Button
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'Monthly Login Stats',
            onPressed: () => _showMonthlyStats(context, attendanceAsync, usersAsync),
          ),
          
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
      body: usersAsync.when(
        data: (users) {
          final staff = users.where((u) => u.role != UserRole.it && u.role != UserRole.hr).toList();
          
          if (staff.isEmpty) {
            return const Center(child: Text('No staff accounts found.'));
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.withValues(alpha: 0.1),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Base Salary: 5,000 EGP. Penalty: -166.67 EGP per missed day.',
                        style: TextStyle(fontSize: 12, color: Colors.blue.shade800),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: staff.length,
                  itemBuilder: (context, index) {
                    final user = staff[index];
                    final isSelected = _selectedUserIds.contains(user.uid);
                    
                    // Salary calculation
                    final now = DateTime.now();
                    final attendance = attendanceAsync.value?[user.uid] ?? [];
                    final daysWorked = attendance.length;
                    
                    // Count days since start of month
                    int daysInMonthPassed = now.day;
                    final missingDays = daysInMonthPassed - daysWorked;
                    final penalty = (missingDays > 0) ? missingDays * 166.66666666 : 0.0;
                    final salary = 5000.0 - penalty;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          CheckboxListTile(
                            value: isSelected,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedUserIds.add(user.uid);
                                } else {
                                  _selectedUserIds.remove(user.uid);
                                }
                              });
                            },
                            title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('ID: ${user.uid.substring(0, 8)} | Salary: ${salary.toStringAsFixed(2)} EGP'),
                            secondary: CircleAvatar(
                              backgroundColor: _getRoleColor(user.role),
                              child: Text(user.role.value[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(72, 0, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _detailRow('Email', user.email),
                                _detailRow('Age', '${user.age} years'),
                                _detailRow('Password', user.password ?? 'N/A'),
                                _detailRow('Family', '${user.isMarried ? "Married" : "Single"} | ${user.hasChildren ? "${user.childrenCount} Kids" : "No Kids"}'),
                                const Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Days Logged: $daysWorked', style: const TextStyle(fontSize: 12)),
                                    Text('Deductions: -${penalty.toStringAsFixed(2)} EGP', style: const TextStyle(fontSize: 12, color: Colors.red)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(width: 70, child: Text('$label:', style: const TextStyle(fontSize: 12, color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.employee: return Colors.blue;
      case UserRole.manager: return Colors.green;
      case UserRole.owner: return Colors.orange;
      default: return Colors.grey;
    }
  }

  void _showMonthlyStats(BuildContext context, AsyncValue<Map<String, List<String>>> attendance, AsyncValue<List<User>> users) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly Login Counts'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: users.value?.where((u) => u.role != UserRole.it).length ?? 0,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final user = users.value!.where((u) => u.role != UserRole.it).toList()[index];
              final count = attendance.value?[user.uid]?.length ?? 0;
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(user.fullName),
                trailing: Chip(
                  label: Text('$count Logins'),
                  backgroundColor: Colors.blue.withValues(alpha: 0.1),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _NotificationBadge extends StatelessWidget {
  final List<User> logins;

  const _NotificationBadge({required this.logins});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () => _showTodayLogins(context),
        ),
        if (logins.isNotEmpty)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '${logins.length}',
                style: const TextStyle(color: Colors.white, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  void _showTodayLogins(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Today\'s Logins'),
        content: logins.isEmpty 
          ? const Text('No staff logins recorded today.')
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: logins.map((u) => ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text(u.fullName),
                subtitle: Text('Role: ${u.role.value.toUpperCase()}'),
              )).toList(),
            ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}
