import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';
import '../../core/theme/app_theme.dart';

import '../widgets/theme_toggle_button.dart';

class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const [
          ThemeToggleButton(),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'DRK',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
            const Text(
              '(Digital Report Keeper)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 60),
            _RoleButton(
              role: UserRole.employee,
              title: 'Employee',
              onTap: () {
                context.push('${AppConstants.requestAccountRoute}?role=employee');
              },
            ),
            const SizedBox(height: 16),
            _RoleButton(
              role: UserRole.manager,
              title: 'Manager',
              onTap: () {
                context.push('${AppConstants.requestAccountRoute}?role=manager');
              },
            ),
            const SizedBox(height: 16),
            _RoleButton(
              role: UserRole.hr,
              title: 'HR',
              onTap: () {
                context.push('${AppConstants.requestAccountRoute}?role=hr');
              },
            ),
            const SizedBox(height: 16),
            _RoleButton(
              role: UserRole.owner,
              title: 'Owner',
              onTap: () {
                context.push('${AppConstants.requestAccountRoute}?role=owner');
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

class _RoleButton extends StatelessWidget {
  final UserRole role;
  final String title;
  final VoidCallback onTap;

  const _RoleButton({
    required this.role,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
