import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

class ManagementNotifier extends StateNotifier<ManagementState> {
  ManagementNotifier() : super(ManagementState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadDashboardStats() async {
    try {
      state = state.copyWith(loading: true);
      final stats = await _apiService.getManagementStats();
      state = state.copyWith(
        stats: stats,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> loadPendingAlumni() async {
    try {
      final pendingAlumni = await _apiService.getPendingAlumni();
      state = state.copyWith(pendingAlumni: pendingAlumni);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> verifyAlumni(String userId, bool approved, String reason) async {
    try {
      state = state.copyWith(processing: userId);
      await _apiService.verifyAlumni(userId, approved, reason);
      
      // Remove from pending list
      final updatedPending = state.pendingAlumni
          .where((alumni) => alumni['id'] != userId)
          .toList();
      
      state = state.copyWith(
        pendingAlumni: updatedPending,
        processing: null,
      );
    } catch (e) {
      state = state.copyWith(
        processing: null,
        error: e.toString(),
      );
    }
  }
  
  Future<void> loadStudentAnalytics() async {
    try {
      final analytics = await _apiService.getAllStudentsAnalytics();
      state = state.copyWith(studentAnalytics: analytics);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> loadEventRequests() async {
    try {
      final requests = await _apiService.getAllAlumniEventRequests();
      state = state.copyWith(eventRequests: requests);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> approveEventRequest(String requestId) async {
    try {
      await _apiService.approveAlumniEventRequest(requestId);
      await loadEventRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> rejectEventRequest(String requestId, String reason) async {
    try {
      await _apiService.rejectAlumniEventRequest(requestId, reason: reason);
      await loadEventRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

class ManagementState {
  final Map<String, dynamic> stats;
  final List<Map<String, dynamic>> pendingAlumni;
  final List<Map<String, dynamic>> studentAnalytics;
  final List<Map<String, dynamic>> eventRequests;
  final bool loading;
  final String? processing;
  final String? error;
  
  ManagementState({
    required this.stats,
    required this.pendingAlumni,
    required this.studentAnalytics,
    required this.eventRequests,
    required this.loading,
    this.processing,
    this.error,
  });
  
  ManagementState.initial()
      : stats = {},
        pendingAlumni = [],
        studentAnalytics = [],
        eventRequests = [],
        loading = false,
        processing = null,
        error = null;
  
  ManagementState copyWith({
    Map<String, dynamic>? stats,
    List<Map<String, dynamic>>? pendingAlumni,
    List<Map<String, dynamic>>? studentAnalytics,
    List<Map<String, dynamic>>? eventRequests,
    bool? loading,
    String? processing,
    String? error,
  }) {
    return ManagementState(
      stats: stats ?? this.stats,
      pendingAlumni: pendingAlumni ?? this.pendingAlumni,
      studentAnalytics: studentAnalytics ?? this.studentAnalytics,
      eventRequests: eventRequests ?? this.eventRequests,
      loading: loading ?? this.loading,
      processing: processing ?? this.processing,
      error: error ?? this.error,
    );
  }
}

final managementProvider = StateNotifierProvider<ManagementNotifier, ManagementState>((ref) {
  return ManagementNotifier();
});