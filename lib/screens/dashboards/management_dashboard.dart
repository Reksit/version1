import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/gradient_background.dart';
import '../../widgets/common/glass_card.dart';
import '../features/password_change_screen.dart';
import '../features/user_chat_screen.dart';
import '../features/dashboard_stats_screen.dart';
import '../features/alumni_verification_screen.dart';
import '../features/student_analytics_screen.dart';
import '../features/activity_heatmap_screen.dart';
import '../features/alumni_directory_screen.dart';
import '../features/job_board_screen.dart';
import '../features/events_screen.dart';

class ManagementDashboard extends StatefulWidget {
  const ManagementDashboard({super.key});

  @override
  State<ManagementDashboard> createState() => _ManagementDashboardState();
}

class _ManagementDashboardState extends State<ManagementDashboard> {
  int _selectedIndex = 0;

  final List<DashboardTab> _tabs = [
    DashboardTab(
      id: 'dashboard-stats',
      name: 'Dashboard',
      icon: Icons.dashboard,
      color: Color(0xFF3B82F6),
    ),
    DashboardTab(
      id: 'student-heatmap',
      name: 'Student Activity',
      icon: Icons.analytics,
      color: Color(0xFF10B981),
    ),
    DashboardTab(
      id: 'ai-analysis',
      name: 'AI Analysis',
      icon: Icons.psychology,
      color: Color(0xFFA855F7),
    ),
    DashboardTab(
      id: 'alumni-verification',
      name: 'Alumni Verification',
      icon: Icons.verified_user,
      color: Color(0xFFF59E0B),
    ),
    DashboardTab(
      id: 'event-management',
      name: 'Event Management',
      icon: Icons.event,
      color: Color(0xFFEF4444),
    ),
    DashboardTab(
      id: 'password',
      name: 'Password',
      icon: Icons.lock,
      color: Color(0xFF8B5CF6),
    ),
    DashboardTab(
      id: 'alumni-network',
      name: 'Alumni Network',
      icon: Icons.people,
      color: Color(0xFF14B8A6),
    ),
    DashboardTab(
      id: 'job-portal',
      name: 'Job Portal',
      icon: Icons.work,
      color: Color(0xFFE11D48),
    ),
    DashboardTab(
      id: 'chat',
      name: 'Communication',
      icon: Icons.chat,
      color: Color(0xFF06B6D4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Management Dashboard'),
      body: GradientBackground(
        child: Column(
          children: [
            // Welcome Section
            Container(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF4444), Color(0xFFA855F7)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF4444).withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${user?.name ?? 'Administrator'}!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Monitor and oversee the entire system',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFEF4444).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Administrator',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Navigation Tabs
            Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _tabs.length,
                itemBuilder: (context, index) {
                  final tab = _tabs[index];
                  final isSelected = _selectedIndex == index;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [tab.color, tab.color.withOpacity(0.8)],
                              )
                            : null,
                        color: isSelected
                            ? null
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? tab.color
                              : Colors.white.withOpacity(0.2),
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: tab.color.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(tab.icon, color: Colors.white, size: 20),
                          const SizedBox(height: 4),
                          Text(
                            tab.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Content
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_tabs[_selectedIndex].id) {
      case 'dashboard-stats':
        return const DashboardStatsScreen();
      case 'student-heatmap':
        return const ActivityHeatmapScreen();
      case 'ai-analysis':
        return const StudentAnalyticsScreen();
      case 'alumni-verification':
        return const AlumniVerificationScreen();
      case 'event-management':
        return const EventsScreen();
      case 'password':
        return const PasswordChangeScreen();
      case 'alumni-network':
        return const AlumniDirectoryScreen();
      case 'job-portal':
        return const JobBoardScreen();
      case 'chat':
        return const UserChatScreen();
      default:
        return _buildPlaceholderContent(_tabs[_selectedIndex].name);
    }
  }

  Widget _buildPlaceholderContent(String tabName) {
    return GlassCard(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.construction,
                color: Color(0xFF3B82F6),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '$tabName Coming Soon',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This feature is under development',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardTab {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  DashboardTab({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}
