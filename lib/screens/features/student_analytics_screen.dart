import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class StudentAnalyticsScreen extends StatefulWidget {
  const StudentAnalyticsScreen({super.key});

  @override
  State<StudentAnalyticsScreen> createState() => _StudentAnalyticsScreenState();
}

class _StudentAnalyticsScreenState extends State<StudentAnalyticsScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _studentsData = [];
  Map<String, dynamic>? _selectedStudent;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStudentsAnalytics();
  }

  Future<void> _loadStudentsAnalytics() async {
    try {
      print('StudentAnalytics: Loading all students analytics...');
      setState(() {
        _loading = true;
      });

      final response = await _apiService.getAllStudentsAnalytics();
      print('StudentAnalytics: Loaded ${response.length} students');

      if (mounted) {
        setState(() {
          _studentsData = response;
          _loading = false;
        });
      }
    } catch (e) {
      print('StudentAnalytics: Failed to load analytics: $e');

      if (mounted) {
        setState(() {
          _studentsData = []; // Set empty list on failure
          _loading = false;
        });

        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load student analytics: ${e.toString()}');
      }
    }
  }

  Future<void> _loadStudentDetails(String userId) async {
    try {
      print('StudentAnalytics: Loading details for user $userId');
      final response = await _apiService.getStudentAnalytics(userId);
      print('StudentAnalytics: Student details loaded successfully');

      if (mounted) {
        setState(() {
          _selectedStudent = response;
        });
      }
    } catch (e) {
      print('StudentAnalytics: Failed to load student details: $e');

      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load student details: ${e.toString()}');
      }
    }
  }

  Color _getPerformanceColor(double performance) {
    if (performance >= 0.8) return const Color(0xFF10B981);
    if (performance >= 0.6) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  String _getPerformanceLabel(double performance) {
    if (performance >= 0.8) return 'Excellent';
    if (performance >= 0.6) return 'Good';
    if (performance >= 0.4) return 'Average';
    return 'Needs Improvement';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Student Analytics',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withOpacity(0.3),
                ),
              ),
              child: Text(
                '${_studentsData.length} students',
                style: const TextStyle(
                  color: Color(0xFF3B82F6),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (_selectedStudent == null) ...[
          // Students List
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: _studentsData.length,
              itemBuilder: (context, index) {
                final student = _studentsData[index];
                final performance = (student['overallPerformance'] ?? 0.0)
                    .toDouble();
                final performanceColor = _getPerformanceColor(performance);

                return GestureDetector(
                  onTap: () => _loadStudentDetails(student['id']),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Student Avatar and Info
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    performanceColor,
                                    performanceColor.withOpacity(0.7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student['name'] ?? 'Unknown',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    student['department'] ?? '',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Performance Indicator
                        Container(
                          width: double.infinity,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: performance,
                            child: Container(
                              decoration: BoxDecoration(
                                color: performanceColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _getPerformanceLabel(performance),
                              style: TextStyle(
                                color: performanceColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${(performance * 100).round()}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Quick Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildQuickStat(
                              'Assessments',
                              student['totalAssessments']?.toString() ?? '0',
                              Icons.quiz,
                            ),
                            _buildQuickStat(
                              'Attendance',
                              '${student['attendanceRate'] ?? 0}%',
                              Icons.calendar_today,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ] else ...[
          // Student Details
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedStudent = null;
                  });
                },
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Text(
                _selectedStudent!['name'] ?? 'Student Details',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Overview Card
                  GlassCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    _getPerformanceColor(
                                      (_selectedStudent!['overallPerformance'] ??
                                              0.0)
                                          .toDouble(),
                                    ),
                                    _getPerformanceColor(
                                      (_selectedStudent!['overallPerformance'] ??
                                              0.0)
                                          .toDouble(),
                                    ).withOpacity(0.7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.person,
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
                                    _selectedStudent!['name'] ?? 'Unknown',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _selectedStudent!['email'] ?? '',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${_selectedStudent!['department']} • ${_selectedStudent!['year']}',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stats Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      _buildDetailStatCard(
                        'Overall Performance',
                        '${((_selectedStudent!['overallPerformance'] ?? 0.0) * 100).round()}%',
                        Icons.trending_up,
                        _getPerformanceColor(
                          (_selectedStudent!['overallPerformance'] ?? 0.0)
                              .toDouble(),
                        ),
                      ),
                      _buildDetailStatCard(
                        'Total Assessments',
                        _selectedStudent!['totalAssessments']?.toString() ??
                            '0',
                        Icons.quiz,
                        const Color(0xFF3B82F6),
                      ),
                      _buildDetailStatCard(
                        'Attendance Rate',
                        '${_selectedStudent!['attendanceRate'] ?? 0}%',
                        Icons.calendar_today,
                        const Color(0xFF10B981),
                      ),
                      _buildDetailStatCard(
                        'Active Tasks',
                        _selectedStudent!['activeTasks']?.toString() ?? '0',
                        Icons.task,
                        const Color(0xFFA855F7),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Recent Activities
                  if (_selectedStudent!['recentActivities'] != null) ...[
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Recent Activities',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...List<Map<String, dynamic>>.from(
                                _selectedStudent!['recentActivities'],
                              )
                              .take(5)
                              .map(
                                (activity) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF3B82F6),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              activity['description'] ?? '',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              activity['timestamp'] ?? '',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.6,
                                                ),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white54, size: 16),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildDetailStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
