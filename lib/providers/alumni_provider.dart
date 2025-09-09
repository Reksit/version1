import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alumni_model.dart';
import '../services/api_service.dart';

class AlumniNotifier extends StateNotifier<AlumniState> {
  AlumniNotifier() : super(AlumniState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadAlumniDirectory() async {
    try {
      state = state.copyWith(loading: true);
      final alumni = await _apiService.getAllVerifiedAlumni();
      state = state.copyWith(
        alumni: alumni.map((a) => AlumniProfile.fromJson(a)).toList(),
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> loadAlumniStats() async {
    try {
      final stats = await _apiService.getAlumniStats();
      state = state.copyWith(stats: stats);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> updateProfile(Map<String, dynamic> profileData) async {
    try {
      state = state.copyWith(updating: true);
      await _apiService.updateAlumniProfile(profileData);
      state = state.copyWith(updating: false);
    } catch (e) {
      state = state.copyWith(
        updating: false,
        error: e.toString(),
      );
    }
  }
  
  void filterAlumni(String query, String? department, String? year) {
    final filtered = state.alumni.where((alumni) {
      final matchesQuery = query.isEmpty ||
          alumni.name.toLowerCase().contains(query.toLowerCase()) ||
          (alumni.currentCompany?.toLowerCase().contains(query.toLowerCase()) ?? false);
      
      final matchesDepartment = department == null || 
          department.isEmpty || 
          alumni.department == department;
      
      final matchesYear = year == null || 
          year.isEmpty || 
          alumni.graduationYear == year;
      
      return matchesQuery && matchesDepartment && matchesYear;
    }).toList();
    
    state = state.copyWith(filteredAlumni: filtered);
  }
}

class AlumniState {
  final List<AlumniProfile> alumni;
  final List<AlumniProfile> filteredAlumni;
  final AlumniStats? stats;
  final bool loading;
  final bool updating;
  final String? error;
  
  AlumniState({
    required this.alumni,
    required this.filteredAlumni,
    this.stats,
    required this.loading,
    required this.updating,
    this.error,
  });
  
  AlumniState.initial()
      : alumni = [],
        filteredAlumni = [],
        stats = null,
        loading = false,
        updating = false,
        error = null;
  
  AlumniState copyWith({
    List<AlumniProfile>? alumni,
    List<AlumniProfile>? filteredAlumni,
    AlumniStats? stats,
    bool? loading,
    bool? updating,
    String? error,
  }) {
    return AlumniState(
      alumni: alumni ?? this.alumni,
      filteredAlumni: filteredAlumni ?? this.filteredAlumni,
      stats: stats ?? this.stats,
      loading: loading ?? this.loading,
      updating: updating ?? this.updating,
      error: error ?? this.error,
    );
  }
}

final alumniProvider = StateNotifierProvider<AlumniNotifier, AlumniState>((ref) {
  return AlumniNotifier();
});