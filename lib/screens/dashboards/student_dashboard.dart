import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/gradient_background.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/loading_widget.dart';
import '../features/ai_assessment_screen.dart';
import '../features/class_assessments_screen.dart';
import '../features/task_management_screen.dart';
import '../features/events_screen.dart';
import '../features/job_board_screen.dart';
import '../features/alumni_directory_screen.dart';
import '../features/ai_chat_screen.dart';
import '../features/user_chat_screen.dart';
import '../features/student_profile_screen.dart';
import '../features/password_change_screen.dart';
import '../features/resume_manager_screen.dart';
import '../features/activity_heatmap_screen.dart';
import '../features/attendance_view_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;

  final List<DashboardTab> _tabs = [
    DashboardTab(
      id: 'profile',
      name: 'My Profile',
      icon: Icons.person,
      color: Color(0xFF3B82F6),
    ),
    DashboardTab(
      id: 'activity',
      name: 'My Activity',
      icon: Icons.analytics,
      color: Color(0xFF10B981),
    ),
    DashboardTab(
      id: 'attendance',
      name: 'Attendance',
      icon: Icons.calendar_today,
      color: Color(0xFFA855F7),
    ),
    DashboardTab(
      id: 'resume',
      name: 'Resume',
      icon: Icons.description,
      color: Color(0xFFF59E0B),
    ),
    DashboardTab(
      id: 'password',
      name: 'Password',
      icon: Icons.lock,
      color: Color(0xFFEF4444),
    ),
    DashboardTab(
      id: 'ai-assessment',
      name: 'AI Practice',
      icon: Icons.psychology,
      color: Color(0xFF6366F1),
    ),
    DashboardTab(
      id: 'class-assessments',
      name: 'Assessments',
      icon: Icons.quiz,
      color: Color(0xFF06B6D4),
    ),
    DashboardTab(
      id: 'tasks',
      name: 'Tasks',
      icon: Icons.task_alt,
      color: Color(0xFFEC4899),
    ),
    DashboardTab(
      id: 'events',
      name: 'Events',
      icon: Icons.event,
      color: Color(0xFF14B8A6),
    ),
    DashboardTab(
      id: 'jobs',
      name: 'Jobs',
      icon: Icons.work,
      color: Color(0xFFF59E0B),
    ),
    DashboardTab(
      id: 'alumni',
      name: 'Alumni',
      icon: Icons.school,
      color: Color(0xFF8B5CF6),
    ),
    DashboardTab(
      id: 'ai-chat',
      name: 'AI Chat',
      icon: Icons.smart_toy,
      color: Color(0xFF10B981),
    ),
    DashboardTab(
      id: 'chat',
      name: 'Messages',
      icon: Icons.chat,
      color: Color(0xFFE11D48),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Student Dashboard'),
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
                          colors: [Color(0xFF3B82F6), Color(0xFFA855F7)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3B82F6).withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.school,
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
                            'Welcome back, ${user?.name ?? 'Student'}!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready to enhance your learning journey',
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
                        color: const Color(0xFF10B981).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF10B981).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Online',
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
                child: _buildContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    switch (_tabs[_selectedIndex].id) {
      case 'profile':
        return const StudentProfileScreen();
      case 'activity':
        return ActivityHeatmapScreen(
          userId: user?.id,
          userName: user?.name,
          showTitle: true,
        );
      case 'attendance':
        return const AttendanceViewScreen();
      case 'resume':
        return const ResumeManagerScreen();
      case 'password':
        return const PasswordChangeScreen();
      case 'ai-assessment':
        return const AIAssessmentScreen();
      case 'class-assessments':
        return const ClassAssessmentsScreen();
      case 'tasks':
        return const TaskManagementScreen();
      case 'events':
        return const EventsScreen();
      case 'jobs':
        return const JobBoardScreen();
      case 'alumni':
        return const AlumniDirectoryScreen();
      case 'ai-chat':
        return const AIChatScreen();
      case 'chat':
        return const UserChatScreen();
      default:
        return const StudentProfileScreen();
    }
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
