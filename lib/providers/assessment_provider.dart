import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/assessment_model.dart';
import '../services/api_service.dart';

class AssessmentNotifier extends StateNotifier<AssessmentState> {
  AssessmentNotifier() : super(AssessmentState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadAssessments() async {
    try {
      state = state.copyWith(loading: true);
      final assessments = await _apiService.getStudentAssessments();
      state = state.copyWith(
        assessments: assessments,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> generateAIAssessment(AIAssessmentConfig config) async {
    try {
      state = state.copyWith(generating: true);
      final assessment = await _apiService.generateAIAssessment(config);
      state = state.copyWith(
        currentAssessment: assessment,
        generating: false,
      );
    } catch (e) {
      state = state.copyWith(
        generating: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> submitAssessment(String assessmentId, Map<String, dynamic> answers) async {
    try {
      state = state.copyWith(submitting: true);
      final result = await _apiService.submitAssessment(assessmentId, answers);
      state = state.copyWith(
        lastResult: result,
        submitting: false,
      );
    } catch (e) {
      state = state.copyWith(
        submitting: false,
        error: e.toString(),
      );
    }
  }
  
  void clearCurrentAssessment() {
    state = state.copyWith(currentAssessment: null, lastResult: null);
  }
}

class AssessmentState {
  final List<Assessment> assessments;
  final Assessment? currentAssessment;
  final AssessmentResult? lastResult;
  final bool loading;
  final bool generating;
  final bool submitting;
  final String? error;
  
  AssessmentState({
    required this.assessments,
    this.currentAssessment,
    this.lastResult,
    required this.loading,
    required this.generating,
    required this.submitting,
    this.error,
  });
  
  AssessmentState.initial()
      : assessments = [],
        currentAssessment = null,
        lastResult = null,
        loading = false,
        generating = false,
        submitting = false,
        error = null;
  
  AssessmentState copyWith({
    List<Assessment>? assessments,
    Assessment? currentAssessment,
    AssessmentResult? lastResult,
    bool? loading,
    bool? generating,
    bool? submitting,
    String? error,
  }) {
    return AssessmentState(
      assessments: assessments ?? this.assessments,
      currentAssessment: currentAssessment ?? this.currentAssessment,
      lastResult: lastResult ?? this.lastResult,
      loading: loading ?? this.loading,
      generating: generating ?? this.generating,
      submitting: submitting ?? this.submitting,
      error: error ?? this.error,
    );
  }
}

final assessmentProvider = StateNotifierProvider<AssessmentNotifier, AssessmentState>((ref) {
  return AssessmentNotifier();
});