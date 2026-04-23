import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../domain/entities/user.dart';
import '../domain/entities/report.dart';
import '../presentation/role_select/role_select_page.dart';
import '../presentation/auth/login_page.dart';
import '../presentation/auth/signup_page.dart';
import '../presentation/employee/home/employee_home_page.dart';
import '../presentation/employee/report/new_report_page.dart';
import '../presentation/widgets/reports_list_page.dart';
import '../presentation/manager/dashboard/manager_dashboard_page.dart';
import '../presentation/owner/dashboard/owner_dashboard_page.dart';
import '../presentation/providers/auth_provider.dart';
import '../core/constants/app_constants.dart';

import '../presentation/it/dashboard/it_dashboard_page.dart';
import '../presentation/hr/dashboard/hr_dashboard_page.dart';
import '../presentation/auth/it_forgot_password_questions_page.dart';
import '../presentation/auth/it_reset_password_page.dart';
import '../presentation/auth/it_login_page.dart';
import '../presentation/auth/request_account_page.dart';

class AppRouter {
  static GoRouter createRouter(Listenable listenable, AuthNotifier authNotifier) {
    return GoRouter(
      initialLocation: AppConstants.loginRoute,
      refreshListenable: listenable,
      redirect: (context, state) {
        final user = authNotifier.currentUser;
        final isLoggedIn = user != null;
        final isPublicPage = state.matchedLocation == AppConstants.loginRoute ||
            state.matchedLocation == AppConstants.itLoginRoute ||
            state.matchedLocation == AppConstants.signupRoute ||
            state.matchedLocation == AppConstants.roleSelectRoute ||
            state.matchedLocation == AppConstants.requestAccountRoute ||
            state.matchedLocation == AppConstants.itForgotPasswordQuestionsRoute ||
            state.matchedLocation == AppConstants.itResetPasswordRoute;

        final isRestrictiveAuthPage = state.matchedLocation == AppConstants.loginRoute ||
            state.matchedLocation == AppConstants.itLoginRoute ||
            state.matchedLocation == AppConstants.signupRoute ||
            state.matchedLocation == AppConstants.roleSelectRoute ||
            state.matchedLocation == AppConstants.requestAccountRoute;

        // If not logged in and not on a public page, redirect to login
        if (!isLoggedIn && !isPublicPage) {
          return AppConstants.loginRoute;
        }

        // If logged in and on a restrictive auth page, redirect to dashboard
        if (isLoggedIn && isRestrictiveAuthPage) {
          // Allow IT to stay on the signup page for provisioning
          if (user.role == UserRole.it && state.matchedLocation == AppConstants.signupRoute) {
            return null;
          }
          return _getRouteForRole(user.role);
        }

        // Check role-based access
        if (isLoggedIn) {
          final hasAccess = _checkRoleAccess(user.role, state.matchedLocation);
          if (!hasAccess) {
            return _getRouteForRole(user.role);
          }
        }

        return null;
      },
      routes: [
        GoRoute(
          path: AppConstants.roleSelectRoute,
          builder: (context, state) => const RoleSelectPage(),
        ),
        GoRoute(
          path: AppConstants.loginRoute,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppConstants.itLoginRoute,
          builder: (context, state) => const ITLoginPage(),
        ),
        GoRoute(
          path: AppConstants.requestAccountRoute,
          builder: (context, state) => const RequestAccountPage(),
        ),
        GoRoute(
          path: AppConstants.signupRoute,
          builder: (context, state) {
            return const SignupPage();
          },
        ),
        GoRoute(
          path: AppConstants.employeeHomeRoute,
          builder: (context, state) => const EmployeeHomePage(),
        ),
        GoRoute(
          path: AppConstants.employeeNewReportRoute,
          builder: (context, state) {
            final report = state.extra as Report?;
            return NewReportPage(existingReport: report);
          },
        ),
        GoRoute(
          path: AppConstants.reportsRoute,
          builder: (context, state) => const ReportsListPage(),
        ),
        GoRoute(
          path: AppConstants.managerDashboardRoute,
          builder: (context, state) => const ManagerDashboardPage(),
        ),
        GoRoute(
          path: AppConstants.ownerDashboardRoute,
          builder: (context, state) => const OwnerDashboardPage(),
        ),
        GoRoute(
          path: AppConstants.hrDashboardRoute,
          builder: (context, state) => const HRDashboardPage(),
        ),
        GoRoute(
          path: AppConstants.itDashboardRoute,
          builder: (context, state) => const ITDashboardPage(),
        ),
        GoRoute(
          path: AppConstants.itForgotPasswordQuestionsRoute,
          builder: (context, state) => const ITForgotPasswordQuestionsPage(),
        ),
        GoRoute(
          path: AppConstants.itResetPasswordRoute,
          builder: (context, state) => const ITResetPasswordPage(),
        ),
      ],
    );
  }

  static String _getRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.employee:
        return AppConstants.employeeHomeRoute;
      case UserRole.manager:
        return AppConstants.managerDashboardRoute;
      case UserRole.owner:
        return AppConstants.ownerDashboardRoute;
      case UserRole.hr:
        return AppConstants.hrDashboardRoute;
      case UserRole.it:
        return AppConstants.itDashboardRoute;
    }
  }

  static bool _checkRoleAccess(UserRole role, String route) {
    switch (role) {
      case UserRole.employee:
        return route == AppConstants.employeeHomeRoute ||
            route == AppConstants.employeeNewReportRoute ||
            route == AppConstants.reportsRoute;
      case UserRole.manager:
        return route == AppConstants.managerDashboardRoute ||
            route == AppConstants.reportsRoute;
      case UserRole.owner:
        return route == AppConstants.ownerDashboardRoute ||
            route == AppConstants.reportsRoute;
      case UserRole.hr:
        return route == AppConstants.hrDashboardRoute ||
            route == AppConstants.reportsRoute;
      case UserRole.it:
        return route == AppConstants.itDashboardRoute ||
            route == AppConstants.signupRoute || // IT can access signup to create accounts
            route == AppConstants.reportsRoute;
    }
  }
}

