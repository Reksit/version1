import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class TaskManagementScreen extends StatefulWidget {
  const TaskManagementScreen({super.key});

  @override
  State<TaskManagementScreen> createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  final _taskNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dueDateController = TextEditingController();
  
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;
  bool _showCreateForm = false;
  Set<String> _expandedTasks = {};
  String? _generatingRoadmap;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _taskNameController.dispose();
    _descriptionController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _apiService.getUserTasks();
      setState(() {
        _tasks = tasks;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to load tasks');
    }
  }

  Future<void> _createTask() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final taskData = {
        'taskName': _taskNameController.text,
        'description': _descriptionController.text,
        'dueDate': _dueDateController.text,
      };

      final newTask = await _apiService.createTask(taskData);
      
      setState(() {
        _tasks.insert(0, newTask);
        _showCreateForm = false;
      });
      
      // Clear form
      _taskNameController.clear();
      _descriptionController.clear();
      _dueDateController.clear();
      
      // Log activity
      try {
        await _apiService.logActivity('TASK_MANAGEMENT', 'Created task: ${_taskNameController.text}');
      } catch (activityError) {
        print('Failed to log task creation activity: $activityError');
      }
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Task created successfully!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to create task');
    }
  }

  Future<void> _generateRoadmap(String taskId) async {
    setState(() {
      _generatingRoadmap = taskId;
    });

    try {
      final updatedTask = await _apiService.generateRoadmap(taskId);
      
      setState(() {
        final index = _tasks.indexWhere((task) => task['id'] == taskId);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
        _expandedTasks.add(taskId);
      });
      
      // Log activity
      try {
        await _apiService.logActivity('TASK_MANAGEMENT', 'Generated AI roadmap for task');
      } catch (activityError) {
        print('Failed to log roadmap generation activity: $activityError');
      }
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Roadmap generated successfully!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to generate roadmap');
    } finally {
      setState(() {
        _generatingRoadmap = null;
      });
    }
  }

  Future<void> _updateTaskStatus(String taskId, String status) async {
    try {
      final updatedTask = await _apiService.updateTaskStatus(taskId, status);
      
      setState(() {
        final index = _tasks.indexWhere((task) => task['id'] == taskId);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
      });
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Task status updated!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to update task status');
    }
  }

  void _toggleTaskExpansion(String taskId) {
    setState(() {
      if (_expandedTasks.contains(taskId)) {
        _expandedTasks.remove(taskId);
      } else {
        _expandedTasks.add(taskId);
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return const Color(0xFFF59E0B);
      case 'IN_PROGRESS':
        return const Color(0xFF3B82F6);
      case 'COMPLETED':
        return const Color(0xFF10B981);
      case 'OVERDUE':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  bool _isOverdue(String dueDate) {
    try {
      final due = DateTime.parse(dueDate);
      final task = _tasks.firstWhere((t) => t['dueDate'] == dueDate);
      return DateTime.now().isAfter(due) && task['status'] != 'COMPLETED';
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    color: const Color(0xFFEC4899).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.task_alt,
                    color: Color(0xFFEC4899),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Task Management',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Organize your goals with AI-powered roadmaps',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomButton(
                  text: 'New Task',
                  onPressed: () {
                    setState(() {
                      _showCreateForm = true;
                    });
                  },
                  icon: Icons.add,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Create Task Form
          if (_showCreateForm)
            GlassCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Create New Task',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _showCreateForm = false;
                            });
                          },
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    CustomTextField(
                      label: 'Task Name',
                      hint: 'Enter task name',
                      controller: _taskNameController,
                      prefixIcon: Icons.task,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Task name is required';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    CustomTextField(
                      label: 'Description',
                      hint: 'Describe your task in detail',
                      controller: _descriptionController,
                      prefixIcon: Icons.description,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Description is required';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    CustomTextField(
                      label: 'Due Date',
                      hint: 'Select due date',
                      controller: _dueDateController,
                      prefixIcon: Icons.calendar_today,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Due date is required';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Create Task',
                            onPressed: _createTask,
                            fullWidth: true,
                            icon: Icons.add,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: 'Cancel',
                            onPressed: () {
                              setState(() {
                                _showCreateForm = false;
                              });
                            },
                            fullWidth: true,
                            variant: ButtonVariant.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          
          if (_showCreateForm) const SizedBox(height: 24),
          
          // Tasks List
          if (_tasks.isEmpty)
            GlassCard(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEC4899).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.task_alt,
                      color: Color(0xFFEC4899),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Tasks Yet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first task to get started',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._tasks.map((task) {
              final isOverdue = _isOverdue(task['dueDate'] ?? '');
              final isExpanded = _expandedTasks.contains(task['id']);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task Header
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        task['taskName'] ?? 'Untitled Task',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(task['status'] ?? 'PENDING').withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _getStatusColor(task['status'] ?? 'PENDING').withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        (task['status'] ?? 'PENDING').replaceAll('_', ' '),
                                        style: TextStyle(
                                          color: _getStatusColor(task['status'] ?? 'PENDING'),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (isOverdue)
                                      Container(
                                        margin: const EdgeInsets.only(left: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: const Color(0xFFEF4444).withOpacity(0.3),
                                          ),
                                        ),
                                        child: const Text(
                                          'OVERDUE',
                                          style: TextStyle(
                                            color: Color(0xFFEF4444),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  task['description'] ?? '',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Task Details
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.white.withOpacity(0.6),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Due: ${task['dueDate'] != null ? DateTime.parse(task['dueDate']).toString().split(' ')[0] : 'No due date'}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.access_time,
                            color: Colors.white.withOpacity(0.6),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Created: ${task['createdAt'] != null ? DateTime.parse(task['createdAt']).toString().split(' ')[0] : 'Unknown'}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Action Buttons
                      Row(
                        children: [
                          if (!(task['roadmapGenerated'] ?? false))
                            Expanded(
                              child: CustomButton(
                                text: _generatingRoadmap == task['id'] ? 'Generating...' : 'Generate Roadmap',
                                onPressed: _generatingRoadmap == task['id'] 
                                    ? null 
                                    : () => _generateRoadmap(task['id']),
                                icon: Icons.map,
                                variant: ButtonVariant.success,
                              ),
                            )
                          else
                            Expanded(
                              child: CustomButton(
                                text: 'View Roadmap',
                                onPressed: () => _toggleTaskExpansion(task['id']),
                                icon: Icons.map,
                                variant: ButtonVariant.primary,
                              ),
                            ),
                          
                          const SizedBox(width: 12),
                          
                          Expanded(
                            child: DropdownButton<String>(
                              value: task['status'] ?? 'PENDING',
                              isExpanded: true,
                              dropdownColor: const Color(0xFF1E293B),
                              style: const TextStyle(color: Colors.white),
                              items: ['PENDING', 'IN_PROGRESS', 'COMPLETED'].map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(status.replaceAll('_', ' ')),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  _updateTaskStatus(task['id'], value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      // Roadmap
                      if ((task['roadmapGenerated'] ?? false) && isExpanded) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.map,
                                    color: Color(0xFF10B981),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'AI Generated Roadmap',
                                    style: TextStyle(
                                      color: Color(0xFF10B981),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (task['roadmap'] != null)
                                ...((task['roadmap'] as List).asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final step = entry.value;
                                  
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF3B82F6),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${index + 1}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            step.toString(),
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList()),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}