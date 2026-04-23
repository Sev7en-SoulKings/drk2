import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';

class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Role'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Choose your role to continue',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            _RoleCard(
              role: UserRole.employee,
              title: 'Employee',
              icon: Icons.person,
              onTap: () {
                context.push('${AppConstants.signupRoute}?role=employee');
              },
            ),
            const SizedBox(height: 16),
            _RoleCard(
              role: UserRole.manager,
              title: 'Manager',
              icon: Icons.manage_accounts,
              onTap: () {
                context.push('${AppConstants.signupRoute}?role=manager');
              },
            ),
            const SizedBox(height: 16),
            _RoleCard(
              role: UserRole.owner,
              title: 'Owner',
              icon: Icons.admin_panel_settings,
              onTap: () {
                context.push('${AppConstants.signupRoute}?role=owner');
              },
            ),
            const SizedBox(height: 40),
            TextButton(
              onPressed: () => context.go(AppConstants.loginRoute),
              child: const Text('Already have an account? Sign in'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final UserRole role;
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

