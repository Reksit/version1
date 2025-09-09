import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class AssessmentInsightsScreen extends StatefulWidget {
  const AssessmentInsightsScreen({super.key});

  @override
  State<AssessmentInsightsScreen> createState() =>
      _AssessmentInsightsScreenState();
}

class _AssessmentInsightsScreenState extends State<AssessmentInsightsScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _assessments = [];
  Map<String, dynamic>? _selectedAssessment;
  Map<String, dynamic>? _insights;
  bool _loading = true;
  bool _loadingInsights = false;

  @override
  void initState() {
    super.initState();
    _loadAssessments();
  }

  Future<void> _loadAssessments() async {
    try {
      final response = await _apiService.getMyAssessments();
      setState(() {
        _assessments = response
            .where(
              (assessment) =>
                  assessment['status']?.toLowerCase() == 'completed' ||
                  assessment['submissions'] != null &&
                      assessment['submissions'] > 0,
            )
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load assessments');
      }
    }
  }

  Future<void> _loadInsights(String assessmentId) async {
    setState(() {
      _loadingInsights = true;
    });

    try {
      final response = await _apiService.getAssessmentInsights(assessmentId);
      setState(() {
        _insights = response;
        _loadingInsights = false;
      });
    } catch (e) {
      setState(() {
        _loadingInsights = false;
      });
      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load assessment insights');
      }
    }
  }

  Color _getScoreColor(double score) {
    if (score >= 0.8) return const Color(0xFF10B981);
    if (score >= 0.6) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  Widget _buildInsightCard(
    String title,
    String value,
    String subtitle,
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
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentPerformance(List<dynamic> students) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Student Performance',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: students.length > 10 ? 10 : students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              final score = (student['score'] ?? 0.0).toDouble();
              final percentage = (student['percentage'] ?? 0.0).toDouble();
              final scoreColor = _getScoreColor(percentage / 100);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [scoreColor, scoreColor.withOpacity(0.7)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 16,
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
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Student ID: ${student['studentId'] ?? 'N/A'}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${score.toInt()}/${_selectedAssessment!['maxMarks']}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${percentage.round()}%',
                          style: TextStyle(
                            color: scoreColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          if (students.length > 10) ...[
            const SizedBox(height: 8),
            Text(
              'Showing top 10 out of ${students.length} students',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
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

    if (_assessments.isEmpty) {
      return GlassCard(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 64,
                color: Colors.white.withOpacity(0.6),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Assessment Data',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Complete assessments with submissions to view insights',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedAssessment == null) ...[
          // Assessment Selection
          const Text(
            'Assessment Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select an assessment to view detailed insights',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),

          Expanded(
            child: ListView.builder(
              itemCount: _assessments.length,
              itemBuilder: (context, index) {
                final assessment = _assessments[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAssessment = assessment;
                        _insights = null;
                      });
                      _loadInsights(assessment['id']);
                    },
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF3B82F6),
                                      Color(0xFF10B981),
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
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white54,
                                size: 16,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              _buildInfoChip(
                                Icons.people,
                                '${assessment['submissions']} submissions',
                              ),
                              const SizedBox(width: 12),
                              _buildInfoChip(
                                Icons.quiz,
                                '${assessment['totalQuestions']} questions',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ] else ...[
          // Insights View
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedAssessment = null;
                    _insights = null;
                  });
                },
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _selectedAssessment!['title'] ?? 'Assessment Insights',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_loadingInsights) ...[
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ] else if (_insights == null) ...[
            const Expanded(
              child: Center(
                child: Text(
                  'No insights available',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Summary Stats
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.2,
                      children: [
                        _buildInsightCard(
                          'Average Score',
                          '${(_insights!['averageScore'] ?? 0).toInt()}/${_selectedAssessment!['maxMarks']}',
                          '${((_insights!['averagePercentage'] ?? 0.0) * 100).round()}% average',
                          Icons.analytics,
                          const Color(0xFF3B82F6),
                        ),
                        _buildInsightCard(
                          'Completion Rate',
                          '${(_insights!['completionRate'] ?? 0.0 * 100).round()}%',
                          '${_insights!['totalSubmissions'] ?? 0} submissions',
                          Icons.check_circle,
                          const Color(0xFF10B981),
                        ),
                        _buildInsightCard(
                          'Highest Score',
                          '${(_insights!['highestScore'] ?? 0).toInt()}/${_selectedAssessment!['maxMarks']}',
                          '${((_insights!['highestPercentage'] ?? 0.0) * 100).round()}% maximum',
                          Icons.trending_up,
                          const Color(0xFFF59E0B),
                        ),
                        _buildInsightCard(
                          'Pass Rate',
                          '${((_insights!['passRate'] ?? 0.0) * 100).round()}%',
                          'Students above 60%',
                          Icons.school,
                          const Color(0xFFA855F7),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Student Performance List
                    if (_insights!['studentResults'] != null &&
                        List<dynamic>.from(
                          _insights!['studentResults'],
                        ).isNotEmpty)
                      _buildStudentPerformance(
                        List<dynamic>.from(_insights!['studentResults']),
                      ),
                  ],
                ),
              ),
            ),
          ],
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
