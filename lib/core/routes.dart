import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/verify_otp_screen.dart';
import '../screens/dashboards/student_dashboard.dart';
import '../screens/dashboards/professor_dashboard.dart';
import '../screens/dashboards/alumni_dashboard.dart';
import '../screens/dashboards/management_dashboard.dart';
import '../screens/profile/user_profile_screen.dart';
import '../screens/debug/debug_screen.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isLoggedIn = authProvider.isAuthenticated;
      final user = authProvider.user;
      
      // If not logged in and trying to access protected routes
      if (!isLoggedIn && !_isAuthRoute(state.uri.path)) {
        return '/login';
      }
      
      // If logged in and on auth routes, redirect to dashboard
      if (isLoggedIn && _isAuthRoute(state.uri.path)) {
        return _getDashboardRoute(user?.role);
      }
      
      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) => VerifyOTPScreen(
          email: state.extra as String? ?? '',
        ),
      ),
      
      // Dashboard Routes
      GoRoute(
        path: '/student',
        builder: (context, state) => const StudentDashboard(),
      ),
      GoRoute(
        path: '/professor',
        builder: (context, state) => const ProfessorDashboard(),
      ),
      GoRoute(
        path: '/alumni',
        builder: (context, state) => const AlumniDashboard(),
      ),
      GoRoute(
        path: '/management',
        builder: (context, state) => const ManagementDashboard(),
      ),
      
      // Profile Routes
      GoRoute(
        path: '/profile/:userId',
        builder: (context, state) => UserProfileScreen(
          userId: state.pathParameters['userId']!,
        ),
      ),
      
      // Debug Route
      GoRoute(
        path: '/debug',
        builder: (context, state) => const DebugScreen(),
      ),
    ],
  );
  
  static bool _isAuthRoute(String location) {
    return location.startsWith('/login') ||
           location.startsWith('/register') ||
           location.startsWith('/verify-otp');
  }
  
  static String _getDashboardRoute(String? role) {
    switch (role?.toUpperCase()) {
      case 'STUDENT':
        return '/student';
      case 'PROFESSOR':
        return '/professor';
      case 'ALUMNI':
        return '/alumni';
      case 'MANAGEMENT':
        return '/management';
      default:
        return '/login';
    }
  }
}