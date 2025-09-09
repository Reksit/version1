import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../models/assessment_model.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';

class AIAssessmentScreen extends StatefulWidget {
  const AIAssessmentScreen({super.key});

  @override
  State<AIAssessmentScreen> createState() => _AIAssessmentScreenState();
}

class _AIAssessmentScreenState extends State<AIAssessmentScreen> {
  final ApiService _apiService = ApiService();
  
  Assessment? _assessment;
  bool _loading = false;
  bool _isActive = false;
  int _currentQuestion = 0;
  List<int> _answers = [];
  int _timeLeft = 0;
  bool _showResults = false;
  AssessmentResult? _results;
  
  String _selectedDomain = '';
  String _selectedDifficulty = '';
  int _numberOfQuestions = 5;
  
  final List<String> _domains = [
    'Computer Science',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'History',
    'Geography'
  ];
  
  final List<String> _difficulties = ['Easy', 'Medium', 'Hard'];

  Future<void> _generateAssessment() async {
    if (_selectedDomain.isEmpty || _selectedDifficulty.isEmpty) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Please select domain and difficulty');
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final config = AIAssessmentConfig(
        domain: _selectedDomain,
        difficulty: _selectedDifficulty,
        numberOfQuestions: _numberOfQuestions,
      );
      
      final assessment = await _apiService.generateAIAssessment(config);
      
      setState(() {
        _assessment = assessment;
        _answers = List.filled(assessment.questions.length, -1);
        _currentQuestion = 0;
        _showResults = false;
        _results = null;
      });
      
      // Log activity
      try {
        await _apiService.logActivity('AI_ASSESSMENT', 'Generated AI assessment');
      } catch (activityError) {
        print('Failed to log activity: $activityError');
      }
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Assessment generated successfully!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError(e.toString());
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _startAssessment() {
    if (_assessment == null) return;
    
    setState(() {
      _isActive = true;
      _timeLeft = _assessment!.duration * 60;
    });
    
    // Start timer
    _startTimer();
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
    if (_assessment == null) return;

    setState(() {
      _isActive = false;
    });

    try {
      final submission = {
        'answers': _answers.asMap().entries.map((entry) => {
          'questionIndex': entry.key,
          'selectedAnswer': entry.value,
        }).toList(),
        'startedAt': DateTime.now().toIso8601String(),
      };

      final result = await _apiService.submitAssessment(_assessment!.id, submission);
      
      setState(() {
        _results = result;
        _showResults = true;
      });
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Assessment completed!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError(e.toString());
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_showResults && _results != null) {
      return _buildResultsView();
    }

    if (_assessment != null && _isActive) {
      return _buildAssessmentView();
    }

    if (_assessment != null && !_isActive) {
      return _buildAssessmentPreview();
    }

    return _buildConfigurationView();
  }

  Widget _buildConfigurationView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.psychology,
                        color: Color(0xFF3B82F6),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'AI Assessment Generator',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Domain Selection
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Domain',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDomain.isEmpty ? null : _selectedDomain,
                          hint: Text(
                            'Select Domain',
                            style: TextStyle(color: Colors.white.withOpacity(0.6)),
                          ),
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: const TextStyle(color: Colors.white),
                          items: _domains.map((domain) {
                            return DropdownMenuItem(
                              value: domain,
                              child: Text(domain),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedDomain = value ?? '';
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Difficulty Selection
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Difficulty',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDifficulty.isEmpty ? null : _selectedDifficulty,
                          hint: Text(
                            'Select Difficulty',
                            style: TextStyle(color: Colors.white.withOpacity(0.6)),
                          ),
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: const TextStyle(color: Colors.white),
                          items: _difficulties.map((difficulty) {
                            return DropdownMenuItem(
                              value: difficulty,
                              child: Text(difficulty),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedDifficulty = value ?? '';
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Number of Questions
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Number of Questions',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _numberOfQuestions,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: const TextStyle(color: Colors.white),
                          items: [5, 10, 15, 20].map((count) {
                            return DropdownMenuItem(
                              value: count,
                              child: Text('$count Questions'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _numberOfQuestions = value ?? 5;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                CustomButton(
                  text: 'Generate Assessment',
                  onPressed: _generateAssessment,
                  loading: _loading,
                  fullWidth: true,
                  icon: Icons.psychology,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentPreview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _assessment!.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                      ),
                      child: Text(
                        _selectedDifficulty,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                Text(
                  _assessment!.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        '${_assessment!.questions.length}',
                        'Questions',
                        Icons.quiz,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        '${_assessment!.duration} min',
                        'Duration',
                        Icons.timer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        '${_assessment!.totalMarks}',
                        'Total Marks',
                        Icons.grade,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                CustomButton(
                  text: 'Start Assessment',
                  onPressed: _startAssessment,
                  fullWidth: true,
                  icon: Icons.play_arrow,
                  variant: ButtonVariant.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentView() {
    final currentQuestion = _assessment!.questions[_currentQuestion];
    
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
                      'Question ${_currentQuestion + 1} of ${_assessment!.questions.length}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (_currentQuestion + 1) / _assessment!.questions.length,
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
                      
                      if (_currentQuestion == _assessment!.questions.length - 1)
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
                  text: 'Take Another Assessment',
                  onPressed: () {
                    setState(() {
                      _assessment = null;
                      _showResults = false;
                      _results = null;
                    });
                  },
                  fullWidth: true,
                  icon: Icons.refresh,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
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
}