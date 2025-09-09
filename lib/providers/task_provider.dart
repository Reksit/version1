import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

class TaskNotifier extends StateNotifier<TaskState> {
  TaskNotifier() : super(TaskState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadTasks() async {
    try {
      state = state.copyWith(loading: true);
      final tasks = await _apiService.getUserTasks();
      state = state.copyWith(
        tasks: tasks,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> createTask(Map<String, dynamic> taskData) async {
    try {
      state = state.copyWith(creating: true);
      final newTask = await _apiService.createTask(taskData);
      final updatedTasks = [newTask, ...state.tasks];
      state = state.copyWith(
        tasks: updatedTasks,
        creating: false,
      );
    } catch (e) {
      state = state.copyWith(
        creating: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> updateTaskStatus(String taskId, String status) async {
    try {
      final updatedTask = await _apiService.updateTaskStatus(taskId, status);
      final updatedTasks = state.tasks.map((task) {
        return task['id'] == taskId ? updatedTask : task;
      }).toList();
      state = state.copyWith(tasks: updatedTasks);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> generateRoadmap(String taskId) async {
    try {
      state = state.copyWith(generatingRoadmap: taskId);
      final updatedTask = await _apiService.generateRoadmap(taskId);
      final updatedTasks = state.tasks.map((task) {
        return task['id'] == taskId ? updatedTask : task;
      }).toList();
      state = state.copyWith(
        tasks: updatedTasks,
        generatingRoadmap: null,
      );
    } catch (e) {
      state = state.copyWith(
        generatingRoadmap: null,
        error: e.toString(),
      );
    }
  }
}

class TaskState {
  final List<Map<String, dynamic>> tasks;
  final bool loading;
  final bool creating;
  final String? generatingRoadmap;
  final String? error;
  
  TaskState({
    required this.tasks,
    required this.loading,
    required this.creating,
    this.generatingRoadmap,
    this.error,
  });
  
  TaskState.initial()
      : tasks = [],
        loading = false,
        creating = false,
        generatingRoadmap = null,
        error = null;
  
  TaskState copyWith({
    List<Map<String, dynamic>>? tasks,
    bool? loading,
    bool? creating,
    String? generatingRoadmap,
    String? error,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      loading: loading ?? this.loading,
      creating: creating ?? this.creating,
      generatingRoadmap: generatingRoadmap ?? this.generatingRoadmap,
      error: error ?? this.error,
    );
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});