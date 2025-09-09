import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class CreateAssessmentScreen extends StatefulWidget {
  const CreateAssessmentScreen({super.key});

  @override
  State<CreateAssessmentScreen> createState() => _CreateAssessmentScreenState();
}

class _CreateAssessmentScreenState extends State<CreateAssessmentScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _maxMarksController = TextEditingController();

  String _selectedType = 'MCQ';
  String _selectedDifficulty = 'Medium';
  bool _isPublic = false;
  bool _randomizeQuestions = false;
  bool _showResults = true;
  DateTime? _dueDate;

  List<Map<String, dynamic>> _questions = [];
  bool _creating = false;

  final List<String> _assessmentTypes = [
    'MCQ',
    'Short Answer',
    'Essay',
    'Mixed',
  ];
  final List<String> _difficulties = ['Easy', 'Medium', 'Hard'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subjectController.dispose();
    _durationController.dispose();
    _maxMarksController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: const Color(0xFF3B82F6),
              onPrimary: Colors.white,
              surface: Colors.grey[800]!,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 23, minute: 59),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.dark(
                primary: const Color(0xFF3B82F6),
                onPrimary: Colors.white,
                surface: Colors.grey[800]!,
                onSurface: Colors.white,
              ),
            ),
            child: child!,
          );
        },
      );

      if (time != null) {
        setState(() {
          _dueDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _addQuestion() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _QuestionDialog(
          onSave: (question) {
            setState(() {
              _questions.add(question);
            });
          },
          assessmentType: _selectedType,
        );
      },
    );
  }

  void _editQuestion(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _QuestionDialog(
          initialQuestion: _questions[index],
          onSave: (question) {
            setState(() {
              _questions[index] = question;
            });
          },
          assessmentType: _selectedType,
        );
      },
    );
  }

  void _deleteQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  Future<void> _createAssessment() async {
    if (!_formKey.currentState!.validate() || _questions.isEmpty) {
      Provider.of<ToastProvider>(context, listen: false).showError(
        'Please fill all required fields and add at least one question',
      );
      return;
    }

    setState(() {
      _creating = true;
    });

    try {
      final assessmentData = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'subject': _subjectController.text.trim(),
        'type': _selectedType,
        'difficulty': _selectedDifficulty,
        'duration': int.tryParse(_durationController.text) ?? 60,
        'maxMarks': int.tryParse(_maxMarksController.text) ?? 100,
        'isPublic': _isPublic,
        'randomizeQuestions': _randomizeQuestions,
        'showResults': _showResults,
        'dueDate': _dueDate?.toIso8601String(),
        'questions': _questions,
      };

      await _apiService.createAssessment(assessmentData);

      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showSuccess('Assessment created successfully');

        // Clear form
        _titleController.clear();
        _descriptionController.clear();
        _subjectController.clear();
        _durationController.clear();
        _maxMarksController.clear();
        setState(() {
          _questions.clear();
          _dueDate = null;
          _selectedType = 'MCQ';
          _selectedDifficulty = 'Medium';
          _isPublic = false;
          _randomizeQuestions = false;
          _showResults = true;
        });
      }
    } catch (e) {
      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to create assessment: ${e.toString()}');
      }
    } finally {
      setState(() {
        _creating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create Assessment',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          Form(
            key: _formKey,
            child: Column(
              children: [
                // Basic Information
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Basic Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Assessment Title *',
                          labelStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (value?.trim().isEmpty ?? true) {
                            return 'Please enter assessment title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _subjectController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Subject *',
                          labelStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (value?.trim().isEmpty ?? true) {
                            return 'Please enter subject';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        style: const TextStyle(color: Colors.white),
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          labelStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Configuration
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Configuration',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedType,
                              style: const TextStyle(color: Colors.white),
                              dropdownColor: Colors.grey[800],
                              decoration: InputDecoration(
                                labelText: 'Assessment Type',
                                labelStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: _assessmentTypes.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedType = value!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedDifficulty,
                              style: const TextStyle(color: Colors.white),
                              dropdownColor: Colors.grey[800],
                              decoration: InputDecoration(
                                labelText: 'Difficulty',
                                labelStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: _difficulties.map((difficulty) {
                                return DropdownMenuItem(
                                  value: difficulty,
                                  child: Text(difficulty),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedDifficulty = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _durationController,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Duration (minutes) *',
                                labelStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true) {
                                  return 'Please enter duration';
                                }
                                if (int.tryParse(value!) == null) {
                                  return 'Please enter a valid number';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _maxMarksController,
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Max Marks *',
                                labelStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true) {
                                  return 'Please enter max marks';
                                }
                                if (int.tryParse(value!) == null) {
                                  return 'Please enter a valid number';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Due Date
                      GestureDetector(
                        onTap: _selectDueDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _dueDate == null
                                    ? 'Select Due Date'
                                    : 'Due: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year} ${_dueDate!.hour}:${_dueDate!.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Options
                      CheckboxListTile(
                        title: const Text(
                          'Public Assessment',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          'Allow all students to take this assessment',
                          style: TextStyle(color: Colors.white70),
                        ),
                        value: _isPublic,
                        onChanged: (value) {
                          setState(() {
                            _isPublic = value ?? false;
                          });
                        },
                        activeColor: const Color(0xFF3B82F6),
                      ),
                      CheckboxListTile(
                        title: const Text(
                          'Randomize Questions',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          'Questions will appear in random order',
                          style: TextStyle(color: Colors.white70),
                        ),
                        value: _randomizeQuestions,
                        onChanged: (value) {
                          setState(() {
                            _randomizeQuestions = value ?? false;
                          });
                        },
                        activeColor: const Color(0xFF3B82F6),
                      ),
                      CheckboxListTile(
                        title: const Text(
                          'Show Results',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: const Text(
                          'Students can see their results after submission',
                          style: TextStyle(color: Colors.white70),
                        ),
                        value: _showResults,
                        onChanged: (value) {
                          setState(() {
                            _showResults = value ?? false;
                          });
                        },
                        activeColor: const Color(0xFF3B82F6),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Questions
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Questions',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _addQuestion,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Question'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3B82F6),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (_questions.isEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.quiz_outlined,
                                  size: 48,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No questions added yet',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Click "Add Question" to create your first question',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        ...List.generate(_questions.length, (index) {
                          final question = _questions[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF3B82F6,
                                        ).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Q${index + 1}',
                                        style: const TextStyle(
                                          color: Color(0xFF3B82F6),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        question['question'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _editQuestion(index),
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.white54,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _deleteQuestion(index),
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                if (question['type'] == 'MCQ' &&
                                    question['options'] != null) ...[
                                  const SizedBox(height: 8),
                                  ...List<String>.from(
                                    question['options'],
                                  ).asMap().entries.map(
                                    (entry) => Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              color:
                                                  entry.key ==
                                                      (question['correctAnswer'] ??
                                                          -1)
                                                  ? const Color(0xFF10B981)
                                                  : Colors.white.withOpacity(
                                                      0.1,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Center(
                                              child: Text(
                                                String.fromCharCode(
                                                  65 + entry.key,
                                                ),
                                                style: TextStyle(
                                                  color:
                                                      entry.key ==
                                                          (question['correctAnswer'] ??
                                                              -1)
                                                      ? Colors.white
                                                      : Colors.white54,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              entry.value,
                                              style: TextStyle(
                                                color:
                                                    entry.key ==
                                                        (question['correctAnswer'] ??
                                                            -1)
                                                    ? Colors.white
                                                    : Colors.white70,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Create Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _creating ? null : _createAssessment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _creating
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Creating Assessment...'),
                            ],
                          )
                        : const Text(
                            'Create Assessment',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionDialog extends StatefulWidget {
  final Map<String, dynamic>? initialQuestion;
  final Function(Map<String, dynamic>) onSave;
  final String assessmentType;

  const _QuestionDialog({
    this.initialQuestion,
    required this.onSave,
    required this.assessmentType,
  });

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  final _questionController = TextEditingController();
  final _explanationController = TextEditingController();
  final List<TextEditingController> _optionControllers = [];
  int _correctAnswer = 0;
  int _points = 1;

  @override
  void initState() {
    super.initState();

    if (widget.initialQuestion != null) {
      _questionController.text = widget.initialQuestion!['question'] ?? '';
      _explanationController.text =
          widget.initialQuestion!['explanation'] ?? '';
      _correctAnswer = widget.initialQuestion!['correctAnswer'] ?? 0;
      _points = widget.initialQuestion!['points'] ?? 1;

      if (widget.assessmentType == 'MCQ') {
        final options = List<String>.from(
          widget.initialQuestion!['options'] ?? [],
        );
        for (int i = 0; i < 4; i++) {
          final controller = TextEditingController();
          if (i < options.length) {
            controller.text = options[i];
          }
          _optionControllers.add(controller);
        }
      }
    } else {
      if (widget.assessmentType == 'MCQ') {
        for (int i = 0; i < 4; i++) {
          _optionControllers.add(TextEditingController());
        }
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _explanationController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _saveQuestion() {
    if (_questionController.text.trim().isEmpty) {
      return;
    }

    final question = <String, dynamic>{
      'question': _questionController.text.trim(),
      'type': widget.assessmentType,
      'points': _points,
      'explanation': _explanationController.text.trim(),
    };

    if (widget.assessmentType == 'MCQ') {
      final options = _optionControllers.map((c) => c.text.trim()).toList();
      if (options.any((option) => option.isEmpty)) {
        return;
      }
      question['options'] = options;
      question['correctAnswer'] = _correctAnswer;
    }

    widget.onSave(question);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.initialQuestion == null ? 'Add Question' : 'Edit Question',
        style: const TextStyle(color: Colors.white),
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _questionController,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter your question...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (widget.assessmentType == 'MCQ') ...[
                const Text(
                  'Options:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...List.generate(4, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Radio<int>(
                          value: index,
                          groupValue: _correctAnswer,
                          onChanged: (value) {
                            setState(() {
                              _correctAnswer = value!;
                            });
                          },
                          activeColor: const Color(0xFF10B981),
                        ),
                        Text(
                          String.fromCharCode(65 + index),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _optionControllers[index],
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText:
                                  'Option ${String.fromCharCode(65 + index)}',
                              hintStyle: const TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],

              Row(
                children: [
                  const Text('Points: ', style: TextStyle(color: Colors.white)),
                  Expanded(
                    child: Slider(
                      value: _points.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: _points.toString(),
                      activeColor: const Color(0xFF3B82F6),
                      onChanged: (value) {
                        setState(() {
                          _points = value.round();
                        });
                      },
                    ),
                  ),
                ],
              ),

              TextField(
                controller: _explanationController,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Explanation (optional)',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _saveQuestion, child: const Text('Save')),
      ],
    );
  }
}
