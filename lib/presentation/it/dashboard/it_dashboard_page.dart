import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/account_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../widgets/theme_toggle_button.dart';

class ITDashboardPage extends ConsumerWidget {
  const ITDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(requestNotifierProvider);
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('IT Management Dashboard'),
        actions: [
          requestsAsync.when(
            data: (requests) => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () => _showRequests(context, ref, requests),
                ),
                if (requests.isNotEmpty)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '${requests.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Account Provisioning',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _RoleCreateButton(
                  role: UserRole.employee,
                  label: 'Employee',
                  icon: Icons.person_add,
                  color: Colors.blue,
                ),
                _RoleCreateButton(
                  role: UserRole.manager,
                  label: 'Manager',
                  icon: Icons.manage_accounts,
                  color: Colors.green,
                ),
                _RoleCreateButton(
                  role: UserRole.owner,
                  label: 'Owner',
                  icon: Icons.admin_panel_settings,
                  color: Colors.orange,
                ),
                _RoleCreateButton(
                  role: UserRole.hr,
                  label: 'HR',
                  icon: Icons.badge,
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 48),
            const Divider(),
            const SizedBox(height: 24),
            const Text(
              'Provisioned Accounts',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            usersAsync.when(
              data: (users) {
                final filteredUsers = users.where((u) => u.role != UserRole.it).toList();
                if (filteredUsers.isEmpty) {
                  return const Center(child: Text('No accounts provisioned yet.'));
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getRoleColor(user.role),
                          child: Icon(_getRoleIcon(user.role), color: Colors.white, size: 20),
                        ),
                        title: Text(user.fullName),
                        subtitle: Text('Role: ${user.role.value.toUpperCase()} • Age: ${user.age}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoRow(Icons.email, 'Email', user.email),
                                _infoRow(Icons.lock, 'Password', user.password ?? 'N/A'),
                                _infoRow(Icons.cake, 'DOB', user.dateOfBirth != null ? DateFormat('yyyy-MM-dd').format(user.dateOfBirth!) : 'N/A'),
                                _infoRow(Icons.person, 'Gender', user.gender ?? 'N/A'),
                                _infoRow(Icons.favorite, 'Marital Status', user.isMarried ? 'Married (${user.partnerStatus})' : 'Not Married'),
                                _infoRow(Icons.child_care, 'Children', user.hasChildren ? '${user.childrenCount}' : 'None'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.employee: return Colors.blue;
      case UserRole.manager: return Colors.green;
      case UserRole.owner: return Colors.orange;
      case UserRole.hr: return Colors.purple;
      default: return Colors.grey;
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.employee: return Icons.person;
      case UserRole.manager: return Icons.manage_accounts;
      case UserRole.owner: return Icons.admin_panel_settings;
      case UserRole.hr: return Icons.badge;
      default: return Icons.person;
    }
  }

  void _showRequests(BuildContext context, WidgetRef ref, List<AccountRequest> requests) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Access Requests',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (requests.isEmpty)
                const Center(child: Text('No pending requests.'))
              else
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 4,
                        child: Column(
                          children: [
                            ListTile(
                              tileColor: Colors.blue.withValues(alpha: 0.1),
                              title: Text(req.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Requested: ${req.requestedRole.value.toUpperCase()}'),
                              trailing: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  final uri = Uri(
                                    path: AppConstants.signupRoute,
                                    queryParameters: {
                                      'role': req.requestedRole.value,
                                      'id': req.id,
                                      'name': req.fullName,
                                      'dob': DateFormat('yyyy-MM-dd').format(req.dateOfBirth),
                                      'gender': req.gender,
                                      'married': req.isMarried.toString(),
                                      'partner': req.partnerStatus ?? '',
                                      'hasChildren': req.hasChildren.toString(),
                                      'children': req.childrenCount.toString(),
                                    },
                                  );
                                  context.push(uri.toString());
                                },
                                child: const Text('Provision'),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      _badge(Icons.cake, DateFormat('yyyy-MM-dd').format(req.dateOfBirth)),
                                      const SizedBox(width: 8),
                                      _badge(Icons.person, req.gender),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _badge(Icons.favorite, req.isMarried ? 'Married (${req.partnerStatus})' : 'Single'),
                                      const SizedBox(width: 8),
                                      _badge(Icons.child_care, req.hasChildren ? '${req.childrenCount} Children' : 'No Kids'),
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
          ),
        ),
      ),
    );
  }

  Widget _badge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.blue),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _RoleCreateButton extends StatelessWidget {
  final UserRole role;
  final String label;
  final IconData icon;
  final Color color;

  const _RoleCreateButton({
    required this.role,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 64 - 16) / 2, // 2 column grid
      child: ElevatedButton.icon(
        onPressed: () {
          context.push('${AppConstants.signupRoute}?role=${role.value}');
        },
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
