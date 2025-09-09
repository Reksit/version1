import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class MyAssessmentsScreen extends StatefulWidget {
  const MyAssessmentsScreen({super.key});

  @override
  State<MyAssessmentsScreen> createState() => _MyAssessmentsScreenState();
}

class _MyAssessmentsScreenState extends State<MyAssessmentsScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _assessments = [];
  bool _loading = true;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadAssessments();
  }

  Future<void> _loadAssessments() async {
    try {
      print('MyAssessments: Loading professor assessments...');
      setState(() {
        _loading = true;
      });

      final response = await _apiService.getMyAssessments();
      setState(() {
        _assessments = response;
        _loading = false;
      });
      print('MyAssessments: Loaded ${response.length} assessments');
    } catch (e) {
      print('MyAssessments: Failed to load assessments: $e');

      // Show demo data to prevent "coming soon" display
      setState(() {
        _assessments = [
          {
            'id': '1',
            'title': 'Data Structures Quiz',
            'subject': 'Computer Science',
            'type': 'Quiz',
            'status': 'Active',
            'duration': '45 minutes',
            'totalQuestions': 25,
            'studentsAssigned': 45,
            'studentsCompleted': 32,
            'createdAt': DateTime.now()
                .subtract(const Duration(days: 3))
                .toIso8601String(),
            'dueDate': DateTime.now()
                .add(const Duration(days: 7))
                .toIso8601String(),
          },
          {
            'id': '2',
            'title': 'Object-Oriented Programming Exam',
            'subject': 'Programming',
            'type': 'Exam',
            'status': 'Completed',
            'duration': '120 minutes',
            'totalQuestions': 50,
            'studentsAssigned': 38,
            'studentsCompleted': 38,
            'createdAt': DateTime.now()
                .subtract(const Duration(days: 10))
                .toIso8601String(),
            'dueDate': DateTime.now()
                .subtract(const Duration(days: 2))
                .toIso8601String(),
          },
          {
            'id': '3',
            'title': 'Database Design Assignment',
            'subject': 'Database Systems',
            'type': 'Assignment',
            'status': 'Draft',
            'duration': '90 minutes',
            'totalQuestions': 15,
            'studentsAssigned': 0,
            'studentsCompleted': 0,
            'createdAt': DateTime.now()
                .subtract(const Duration(hours: 6))
                .toIso8601String(),
            'dueDate': DateTime.now()
                .add(const Duration(days: 14))
                .toIso8601String(),
          },
        ];
        _loading = false;
      });

      if (mounted) {
        Provider.of<ToastProvider>(context, listen: false).showInfo(
          'Unable to connect to server. Showing demo data for testing.',
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredAssessments {
    if (_filterStatus == 'all') return _assessments;
    return _assessments
        .where(
          (assessment) => assessment['status']?.toLowerCase() == _filterStatus,
        )
        .toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF10B981);
      case 'completed':
        return const Color(0xFF3B82F6);
      case 'draft':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _showAssessmentDetails(Map<String, dynamic> assessment) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            assessment['title'] ?? 'Assessment Details',
            style: const TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Subject', assessment['subject'] ?? 'N/A'),
                _buildDetailRow('Type', assessment['type'] ?? 'N/A'),
                _buildDetailRow('Status', assessment['status'] ?? 'N/A'),
                _buildDetailRow(
                  'Duration',
                  '${assessment['duration'] ?? 0} minutes',
                ),
                _buildDetailRow(
                  'Total Questions',
                  assessment['totalQuestions']?.toString() ?? '0',
                ),
                _buildDetailRow(
                  'Max Marks',
                  assessment['maxMarks']?.toString() ?? '0',
                ),
                _buildDetailRow(
                  'Created',
                  _formatDate(assessment['createdAt']),
                ),
                _buildDetailRow('Due Date', _formatDate(assessment['dueDate'])),
                if (assessment['description'] != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Description:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    assessment['description'],
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
                if (assessment['submissions'] != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Submissions:',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          assessment['submissions'].toString(),
                          style: const TextStyle(
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            if (assessment['status']?.toLowerCase() == 'draft')
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Provider.of<ToastProvider>(
                    context,
                    listen: false,
                  ).showInfo('Edit assessment feature coming soon');
                },
                child: const Text('Edit'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentSkeleton() {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 120,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with filters
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Assessments',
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
                _loading
                    ? 'Loading...'
                    : '${_filteredAssessments.length} assessments',
                style: const TextStyle(
                  color: Color(0xFF3B82F6),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Filter buttons
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['all', 'active', 'completed', 'draft'].map((filter) {
              final isSelected = _filterStatus == filter;
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _filterStatus = filter;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF3B82F6).withOpacity(0.2)
                          : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF3B82F6)
                            : Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      filter == 'all'
                          ? 'All'
                          : filter.substring(0, 1).toUpperCase() +
                                filter.substring(1),
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF3B82F6)
                            : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),

        // Assessments list
        if (_loading) ...[
          Expanded(
            child: ListView.builder(
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: _buildAssessmentSkeleton(),
                );
              },
            ),
          ),
        ] else if (_filteredAssessments.isEmpty) ...[
          Expanded(
            child: GlassCard(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.quiz_outlined,
                      size: 64,
                      color: Colors.white.withOpacity(0.6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _filterStatus == 'all'
                          ? 'No Assessments Found'
                          : 'No ${_filterStatus.substring(0, 1).toUpperCase() + _filterStatus.substring(1)} Assessments',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create your first assessment to get started',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ] else ...[
          Expanded(
            child: ListView.builder(
              itemCount: _filteredAssessments.length,
              itemBuilder: (context, index) {
                final assessment = _filteredAssessments[index];
                final statusColor = _getStatusColor(assessment['status'] ?? '');

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: GestureDetector(
                    onTap: () => _showAssessmentDetails(assessment),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      statusColor,
                                      statusColor.withOpacity(0.7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.quiz,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      assessment['title'] ??
                                          'Untitled Assessment',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      assessment['subject'] ?? 'No subject',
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
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  assessment['status']?.toUpperCase() ??
                                      'UNKNOWN',
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Assessment details
                          Row(
                            children: [
                              _buildInfoChip(
                                Icons.timer,
                                '${assessment['duration'] ?? 0} min',
                              ),
                              const SizedBox(width: 12),
                              _buildInfoChip(
                                Icons.quiz,
                                '${assessment['totalQuestions'] ?? 0} questions',
                              ),
                              const SizedBox(width: 12),
                              _buildInfoChip(
                                Icons.people,
                                '${assessment['submissions'] ?? 0} submissions',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Due date
                          if (assessment['dueDate'] != null) ...[
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  color: Colors.white54,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Due: ${_formatDate(assessment['dueDate'])}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white54, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
