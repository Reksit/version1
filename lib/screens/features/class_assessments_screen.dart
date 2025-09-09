import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'dart:math' as math;

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../models/assessment_model.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';

class ClassAssessmentsScreen extends StatefulWidget {
  const ClassAssessmentsScreen({super.key});

  @override
  State<ClassAssessmentsScreen> createState() => _ClassAssessmentsScreenState();
}

class _ClassAssessmentsScreenState extends State<ClassAssessmentsScreen> {
  final ApiService _apiService = ApiService();
  
  List<Assessment> _assessments = [];
  Assessment? _activeAssessment;
  bool _loading = true;
  bool _isActive = false;
  int _currentQuestion = 0;
  List<int> _answers = [];
  int _timeLeft = 0;
  bool _showResults = false;
  AssessmentResult? _results;
  Set<String> _submittedAssessments = {};

  @override
  void initState() {
    super.initState();
    _loadAssessments();
    _loadSubmissionStatus();
  }

  void _loadSubmissionStatus() {
    // Load from local storage or shared preferences
    // For now, using a simple set
    setState(() {
      _submittedAssessments = {};
    });
  }

  void _saveSubmissionStatus(String assessmentId) {
    setState(() {
      _submittedAssessments.add(assessmentId);
    });
  }

  Future<void> _loadAssessments() async {
    try {
      final assessments = await _apiService.getStudentAssessments();
      setState(() {
        _assessments = assessments;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      // Don't show error for no assessments available
      if (!e.toString().contains('404')) {
        Provider.of<ToastProvider>(context, listen: false)
            .showError('Failed to load assessments');
      }
      setState(() {
        _assessments = [];
      });
    }
  }

  void _startAssessment(Assessment assessment) {
    final now = DateTime.now();
    final startTime = DateTime.parse(assessment.startTime);
    final endTime = DateTime.parse(assessment.endTime);

    if (now.isBefore(startTime)) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Assessment has not started yet');
      return;
    }

    if (now.isAfter(endTime)) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Assessment has ended');
      return;
    }

    if (_submittedAssessments.contains(assessment.id)) {
      Provider.of<ToastProvider>(context, listen: false)
          .showWarning('You have already submitted this assessment');
      return;
    }

    setState(() {
      _activeAssessment = assessment;
      _answers = List.filled(assessment.questions.length, -1);
      _currentQuestion = 0;
      _timeLeft = math.min(assessment.duration * 60, endTime.difference(now).inSeconds);
      _isActive = true;
      _showResults = false;
      _results = null;
    });

    _startTimer();
    
    // Log activity
    _apiService.logActivity('ASSESSMENT_STARTED', 'Started class assessment: ${assessment.title}');
    
    Provider.of<ToastProvider>(context, listen: false)
        .showInfo('Assessment started! Good luck!');
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_isActive && _timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
        _startTimer();
      } else if (_timeLeft <= 0) {
        _submitAssessment();
      }
    });
  }

  Future<void> _submitAssessment() async {
    if (_activeAssessment == null) return;

    setState(() {
      _isActive = false;
    });

    try {
      final submission = {
        'answers': _answers.asMap().entries.map((entry) {
          return {
            'questionIndex': entry.key,
            'selectedAnswer': entry.value,
          };
        }).toList(),
        'startedAt': DateTime.now().toIso8601String(),
      };

      final result = await _apiService.submitAssessment(_activeAssessment!.id, submission);
      
      setState(() {
        _results = result;
        _showResults = true;
      });
      
      _saveSubmissionStatus(_activeAssessment!.id);
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Assessment submitted successfully!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to submit assessment');
      setState(() {
        _isActive = true;
      });
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  bool _isAssessmentActive(Assessment assessment) {
    final now = DateTime.now();
    final startTime = DateTime.parse(assessment.startTime);
    final endTime = DateTime.parse(assessment.endTime);
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  String _getAssessmentStatus(Assessment assessment) {
    final now = DateTime.now();
    final startTime = DateTime.parse(assessment.startTime);
    final endTime = DateTime.parse(assessment.endTime);

    if (_submittedAssessments.contains(assessment.id)) {
      return 'completed';
    }

    if (now.isAfter(endTime)) {
      return 'missed';
    }

    if (now.isBefore(startTime)) return 'upcoming';
    return 'active';
  }

  @override
  Widget build(BuildContext context) {
    if (_showResults && _results != null) {
      return _buildResultsView();
    }

    if (_activeAssessment != null && _isActive) {
      return _buildAssessmentView();
    }

    return _buildAssessmentsList();
  }

  Widget _buildResultsView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassCard(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF10B981), width: 2),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF10B981),
                    size: 40,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                const Text(
                  'Assessment Completed!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  'Here\'s your performance summary',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildResultCard(
                        '${_results!.score}',
                        'Correct',
                        const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildResultCard(
                        '${_results!.totalMarks - _results!.score}',
                        'Wrong',
                        const Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildResultCard(
                        '${_results!.totalMarks}',
                        'Total',
                        const Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildResultCard(
                        '${_results!.percentage.toStringAsFixed(1)}%',
                        'Score',
                        const Color(0xFFA855F7),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                CustomButton(
                  text: 'Return to Assessments',
                  onPressed: () {
                    setState(() {
                      _showResults = false;
                      _results = null;
                      _activeAssessment = null;
                    });
                    _loadAssessments();
                  },
                  fullWidth: true,
                  icon: Icons.arrow_back,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentView() {
    final currentQuestion = _activeAssessment!.questions[_currentQuestion];
    
    return Column(
      children: [
        // Timer and Progress
        Container(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Time Left: ${_formatTime(_timeLeft)}',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Question ${_currentQuestion + 1} of ${_activeAssessment!.questions.length}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (_currentQuestion + 1) / _activeAssessment!.questions.length,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                ),
              ],
            ),
          ),
        ),
        
        // Question
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentQuestion.question,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Expanded(
                    child: ListView.builder(
                      itemCount: currentQuestion.options.length,
                      itemBuilder: (context, index) {
                        final isSelected = _answers[_currentQuestion] == index;
                        
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _answers[_currentQuestion] = index;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? const Color(0xFF3B82F6).withOpacity(0.2)
                                  : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected 
                                    ? const Color(0xFF3B82F6)
                                    : Colors.white.withOpacity(0.2),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? const Color(0xFF3B82F6)
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected 
                                          ? const Color(0xFF3B82F6)
                                          : Colors.white.withOpacity(0.5),
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    '${String.fromCharCode(65 + index)}. ${currentQuestion.options[index]}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_currentQuestion > 0)
                        CustomButton(
                          text: 'Previous',
                          onPressed: () {
                            setState(() {
                              _currentQuestion--;
                            });
                          },
                          variant: ButtonVariant.secondary,
                        )
                      else
                        const SizedBox.shrink(),
                      
                      if (_currentQuestion == _activeAssessment!.questions.length - 1)
                        CustomButton(
                          text: 'Submit',
                          onPressed: _submitAssessment,
                          variant: ButtonVariant.success,
                        )
                      else
                        CustomButton(
                          text: 'Next',
                          onPressed: () {
                            setState(() {
                              _currentQuestion++;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssessmentsList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          GlassCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF06B6D4).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.quiz,
                    color: Color(0xFF06B6D4),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Class Assessments',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Complete your assigned assessments',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Assessments List
          if (_assessments.isEmpty)
            GlassCard(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF06B6D4).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.quiz,
                      color: Color(0xFF06B6D4),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Assessments Available',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No assessments found for your courses',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._assessments.map((assessment) {
              final status = _getAssessmentStatus(assessment);
              final isActiveNow = _isAssessmentActive(assessment);
              final isSubmitted = _submittedAssessments.contains(assessment.id);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Assessment Header
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  assessment.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  assessment.description,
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
                              color: _getStatusColor(status).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _getStatusColor(status).withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              _getStatusText(status),
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Assessment Details
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailItem(
                              Icons.calendar_today,
                              'Start',
                              DateTime.parse(assessment.startTime).toString().split(' ')[0],
                            ),
                          ),
                          Expanded(
                            child: _buildDetailItem(
                              Icons.access_time,
                              'Duration',
                              '${assessment.duration} min',
                            ),
                          ),
                          Expanded(
                            child: _buildDetailItem(
                              Icons.quiz,
                              'Questions',
                              '${assessment.questions.length}',
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Action Button
                      if (isActiveNow && !isSubmitted && status != 'completed')
                        CustomButton(
                          text: 'Start Assessment',
                          onPressed: () => _startAssessment(assessment),
                          fullWidth: true,
                          icon: Icons.play_arrow,
                          variant: ButtonVariant.success,
                        )
                      else if (status == 'completed' || isSubmitted)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF10B981).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF10B981),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Assessment Completed',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (status == 'upcoming')
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: Text(
                            'Assessment will be available at the scheduled time',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        )
                      else if (status == 'missed' && !isSubmitted)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFEF4444).withOpacity(0.3),
                            ),
                          ),
                          child: const Text(
                            'Assessment Deadline Passed',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFEF4444),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.6),
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'missed':
        return const Color(0xFFEF4444);
      case 'upcoming':
        return const Color(0xFFF59E0B);
      case 'active':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'completed':
        return 'Completed';
      case 'missed':
        return 'Missed';
      case 'upcoming':
        return 'Upcoming';
      case 'active':
        return 'Active';
      default:
        return 'Unknown';
    }
  }
}