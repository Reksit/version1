import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/verify_otp_screen.dart';
import '../screens/dashboards/student_dashboard.dart';
import '../screens/dashboards/professor_dashboard.dart';
import '../screens/dashboards/alumni_dashboard.dart';
import '../screens/dashboards/management_dashboard.dart';
import '../screens/features/ai_assessment_screen.dart';
import '../screens/features/ai_chat_screen.dart';
import '../screens/features/event_management_screen.dart';
import '../screens/features/connections_screen.dart';
import '../screens/features/resume_builder_screen.dart';
import '../screens/features/profile_management_screen.dart';
import '../screens/features/settings_screen.dart';
import '../screens/features/notifications_screen.dart';

class AppRoutes {
  static GoRouter router = GoRouter(
    initialLocation: '/login',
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
      
      // Feature Routes
      GoRoute(
        path: '/ai-assessment',
        builder: (context, state) => const AIAssessmentScreen(),
      ),
      GoRoute(
        path: '/ai-chat',
        builder: (context, state) => const AIChatScreen(),
      ),
      GoRoute(
        path: '/event-management',
        builder: (context, state) => const EventManagementScreen(),
      ),
      GoRoute(
        path: '/connections',
        builder: (context, state) => const ConnectionsScreen(),
      ),
      GoRoute(
        path: '/resume-builder',
        builder: (context, state) => const ResumeBuilderScreen(),
      ),
      GoRoute(
        path: '/profile-management',
        builder: (context, state) => const ProfileManagementScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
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