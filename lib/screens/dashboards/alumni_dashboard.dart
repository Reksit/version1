import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../models/alumni_model.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/common/gradient_background.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/loading_widget.dart';
import '../features/alumni_profile_screen.dart';
import '../features/alumni_directory_screen.dart';
import '../features/connection_requests_screen.dart';
import '../features/password_change_screen.dart';
import '../features/job_board_screen.dart';
import '../features/events_screen.dart';
import '../features/alumni_event_request_screen.dart';
import '../features/user_chat_screen.dart';

class AlumniDashboard extends StatefulWidget {
  const AlumniDashboard({super.key});

  @override
  State<AlumniDashboard> createState() => _AlumniDashboardState();
}

class _AlumniDashboardState extends State<AlumniDashboard> {
  int _selectedIndex = 0;
  AlumniStats? _stats;
  bool _statsLoading = true;

  final ApiService _apiService = ApiService();

  final List<DashboardTab> _tabs = [
    DashboardTab(
      id: 'profile',
      name: 'My Profile',
      icon: Icons.person,
      color: Color(0xFF3B82F6),
    ),
    DashboardTab(
      id: 'directory',
      name: 'Alumni Directory',
      icon: Icons.people,
      color: Color(0xFFA855F7),
    ),
    DashboardTab(
      id: 'connections',
      name: 'Connections',
      icon: Icons.connect_without_contact,
      color: Color(0xFF10B981),
    ),
    DashboardTab(
      id: 'password',
      name: 'Password',
      icon: Icons.lock,
      color: Color(0xFFEF4444),
    ),
    DashboardTab(
      id: 'jobs',
      name: 'Job Board',
      icon: Icons.work,
      color: Color(0xFFF59E0B),
    ),
    DashboardTab(
      id: 'events',
      name: 'Events',
      icon: Icons.event,
      color: Color(0xFF14B8A6),
    ),
    DashboardTab(
      id: 'request-event',
      name: 'Request Event',
      icon: Icons.add_circle,
      color: Color(0xFF8B5CF6),
    ),
    DashboardTab(
      id: 'chat',
      name: 'Chat',
      icon: Icons.chat,
      color: Color(0xFFE11D48),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _apiService.getAlumniStats();
      setState(() {
        _stats = stats;
        _statsLoading = false;
      });
    } catch (e) {
      setState(() {
        _statsLoading = false;
      });
      print('Failed to load alumni stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Alumni Dashboard'),
      body: GradientBackground(
        child: Column(
          children: [
            // Welcome Section
            Container(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                child: Column(
                  children: [
                    Row(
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
                                'Welcome back, ${user?.name ?? 'Alumni'}!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Manage your network and mentor students',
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
                                'Active Alumni',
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

                    // Quick Stats
                    if (_selectedIndex == 0) ...[
                      const SizedBox(height: 24),
                      if (_statsLoading)
                        const NetworkLoadingWidget(
                          message: 'Loading your alumni statistics...',
                        )
                      else if (_stats != null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                _stats!.networkConnections.toString(),
                                'Connections',
                                Icons.people,
                                const Color(0xFF3B82F6),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                _stats!.eventsCount.toString(),
                                'Events',
                                Icons.event,
                                const Color(0xFF10B981),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                _stats!.jobsPosted.toString(),
                                'Jobs Posted',
                                Icons.work,
                                const Color(0xFFA855F7),
                              ),
                            ),
                          ],
                        ),
                      ] else
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Unable to load statistics at this time',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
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
      case 'profile':
        return const AlumniProfileScreen();
      case 'directory':
        return const AlumniDirectoryScreen();
      case 'connections':
        return const ConnectionRequestsScreen();
      case 'password':
        return const PasswordChangeScreen();
      case 'jobs':
        return const JobBoardScreen();
      case 'events':
        return const EventsScreen();
      case 'request-event':
        return const AlumniEventRequestScreen();
      case 'chat':
        return const UserChatScreen();
      default:
        return const AlumniProfileScreen();
    }
  }

  Widget _buildStatCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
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
