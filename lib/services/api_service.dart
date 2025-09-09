import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../models/assessment_model.dart';
import '../models/alumni_model.dart';

class ApiService {
  static const String baseUrl = 'https://finalbackendd.onrender.com/api';
  late Dio _dio;

  // Simple in-memory cache for API responses
  final Map<String, dynamic> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheExpiry = Duration(minutes: 5);

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': 'CampusConnect-Mobile/1.0',
          'Connection': 'keep-alive',
        },
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    // Add retry interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          // Retry logic for connection issues
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.connectionError ||
              error.type == DioExceptionType.receiveTimeout) {
            print('Connection issue, attempting retry: ${error.message}');

            // Retry the request once
            try {
              final response = await _dio.request(
                error.requestOptions.path,
                data: error.requestOptions.data,
                queryParameters: error.requestOptions.queryParameters,
                options: Options(
                  method: error.requestOptions.method,
                  headers: error.requestOptions.headers,
                ),
              );
              return handler.resolve(response);
            } catch (retryError) {
              print('Retry failed: $retryError');
              return handler.next(error);
            }
          }
          return handler.next(error);
        },
      ),
    );

    // Add auth and error handling interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Enhanced error handling like the website
          if (error.response?.statusCode == 401) {
            final errorMessage =
                error.response?.data?['message'] ??
                error.response?.data ??
                error.message ??
                '';

            // Only clear auth on actual authentication failures, not on "not found" errors
            if (errorMessage.toLowerCase().contains('unauthorized') ||
                errorMessage.toLowerCase().contains('invalid token') ||
                errorMessage.toLowerCase().contains('token expired') ||
                errorMessage.toLowerCase().contains('access denied')) {
              print('Authentication token invalid, clearing storage');
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('token');
              await prefs.remove('user');
              // Navigate to login would be handled by the app
            } else {
              // For other 401 errors (like "user not found"), don't clear auth
              print('401 error but not authentication failure: $errorMessage');
            }
          } else if (error.response?.statusCode == 403) {
            // Handle forbidden access without clearing auth
            print('Access forbidden: ${error.response?.data}');
          }
          handler.next(error);
        },
      ),
    );
  }

  // Cache helper methods
  bool _isCacheValid(String key) {
    if (!_cache.containsKey(key)) return false;
    final timestamp = _cacheTimestamps[key];
    if (timestamp == null) return false;
    return DateTime.now().difference(timestamp) < _cacheExpiry;
  }

  void _cacheResponse(String key, dynamic data) {
    _cache[key] = data;
    _cacheTimestamps[key] = DateTime.now();
  }

  T? _getCachedResponse<T>(String key) {
    if (_isCacheValid(key)) {
      return _cache[key] as T?;
    }
    return null;
  }

  // Auth API
  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/signin',
        data: {'email': email, 'password': password},
      );
      return LoginResponse.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> register(Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post('/auth/signup', data: userData);
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> verifyOTP(String email, String otp) async {
    try {
      final response = await _dio.post(
        '/auth/verify-otp',
        data: {'email': email, 'otp': otp},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> resendOTP(String email) async {
    try {
      final response = await _dio.post(
        '/auth/resend-otp',
        queryParameters: {'email': email},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Assessment API
  Future<Assessment> generateAIAssessment(AIAssessmentConfig config) async {
    try {
      final response = await _dio.post(
        '/assessments/generate-ai',
        data: config.toJson(),
      );
      return Assessment.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Assessment>> getStudentAssessments() async {
    try {
      final response = await _dio.get('/assessments/student');
      return (response.data as List)
          .map((json) => Assessment.fromJson(json))
          .toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<AssessmentResult> submitAssessment(
    String assessmentId,
    Map<String, dynamic> submission,
  ) async {
    try {
      final response = await _dio.post(
        '/assessments/$assessmentId/submit',
        data: submission,
      );
      return AssessmentResult.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Alumni API
  Future<Map<String, dynamic>> getAlumniProfile() async {
    try {
      final response = await _dio.get('/alumni/my-profile');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> updateAlumniProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _dio.put('/alumni/my-profile', data: profileData);
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getPendingConnectionRequests() async {
    try {
      final response = await _dio.get('/connections/pending');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> acceptConnectionRequest(String requestId) async {
    try {
      final response = await _dio.post('/connections/$requestId/accept');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> rejectConnectionRequest(String requestId) async {
    try {
      final response = await _dio.post('/connections/$requestId/reject');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getJobs() async {
    try {
      final response = await _dio.get('/jobs');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> postJob(Map<String, dynamic> jobData) async {
    try {
      final response = await _dio.post('/jobs', data: jobData);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> submitEventRequest(Map<String, dynamic> requestData) async {
    try {
      final response = await _dio.post(
        '/api/alumni-events/request',
        data: requestData,
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllVerifiedAlumni() async {
    try {
      print('API: Requesting verified alumni from /api/alumni-directory');
      final response = await _dio.get('/api/alumni-directory');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      print('API: Verified alumni request failed: $e');
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllVerifiedAlumniForAlumni() async {
    try {
      final response = await _dio.get('/api/alumni-directory/for-alumni');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAlumniProfileById(String alumniId) async {
    try {
      final response = await _dio.get('/api/alumni-directory/$alumniId');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> searchAlumni(String query) async {
    try {
      final response = await _dio.get(
        '/api/alumni-directory/search?query=$query',
      );
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAlumniStatistics() async {
    try {
      final response = await _dio.get('/api/alumni-directory/statistics');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<AlumniStats> getAlumniStats() async {
    try {
      final response = await _dio.get('/alumni/stats');
      return AlumniStats.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Events API
  Future<List<dynamic>> getApprovedEvents() async {
    try {
      print('Attempting to fetch approved events...');
      final response = await _dio.get('/api/events/approved');
      print('Events API - Success: ${response.data?.length ?? 0} events');
      return response.data ?? [];
    } catch (e) {
      print('Events API - Primary endpoint failed, trying fallback...');
      // Fallback to debug endpoint like the website
      try {
        final response = await _dio.get('/api/debug/events');
        print(
          'Events API - Fallback success: ${response.data?['events']?.length ?? 0} events',
        );
        return response.data['events'] ?? [];
      } catch (fallbackError) {
        print('Events API - Both endpoints failed');
        print('Primary error: $e');
        print('Fallback error: $fallbackError');
        throw _handleError(e);
      }
    }
  }

  Future<void> updateEventAttendance(String eventId, bool attending) async {
    try {
      await _dio.post(
        '/api/events/$eventId/attendance',
        data: {'attending': attending},
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Chat API
  Future<List<Map<String, dynamic>>> getConversations() async {
    try {
      final response = await _dio.get('/chat/conversations');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _dio.get('/chat/users');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getChatHistory(String userId) async {
    try {
      final response = await _dio.get('/chat/history/$userId');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendMessage(
    String receiverId,
    String message,
  ) async {
    try {
      final response = await _dio.post(
        '/chat/send',
        data: {'receiverId': receiverId, 'message': message},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> markMessagesAsRead(String userId) async {
    try {
      final response = await _dio.put('/chat/mark-read/$userId');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendAIMessage(String message) async {
    try {
      final response = await _dio.post('/chat/ai', data: {'message': message});
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Activity API
  Future<void> logActivity(String type, String description) async {
    try {
      await _dio.post(
        '/activities',
        data: {'type': type, 'description': description},
      );
    } catch (e) {
      // Don't throw error for activity logging failures
      print('Failed to log activity: $e');
    }
  }

  Future<Map<String, dynamic>> getHeatmapData(String userId) async {
    try {
      final response = await _dio.get('/activities/heatmap/$userId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Connection API
  Future<void> sendConnectionRequest(String recipientId, String message) async {
    try {
      await _dio.post(
        '/connections/send-request',
        data: {'recipientId': recipientId, 'message': message},
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getConnectionStatus(String userId) async {
    try {
      final response = await _dio.get('/connections/status/$userId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Password API
  Future<String> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final response = await _dio.post(
        '/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Resume API
  Future<Map<String, dynamic>> uploadResume(File file) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
      });
      final response = await _dio.post('/resumes/upload', data: formData);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getMyResumes() async {
    try {
      final response = await _dio.get('/resumes/my');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> analyzeResumeATS(String resumeId) async {
    try {
      final response = await _dio.post('/resumes/$resumeId/analyze-ats');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getCurrentResume() async {
    try {
      final response = await _dio.get('/resumes/current');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> activateResume(String resumeId) async {
    try {
      final response = await _dio.put('/resumes/$resumeId/activate');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> deleteResume(String resumeId) async {
    try {
      final response = await _dio.delete('/resumes/$resumeId');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> renameResume(String resumeId, String newName) async {
    try {
      final response = await _dio.put(
        '/resumes/$resumeId/rename',
        data: {'fileName': newName},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Additional Resume APIs matching website
  Future<String> sendATSToManagement(String resumeId) async {
    try {
      final response = await _dio.post('/resumes/$resumeId/send-ats-to-management');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> searchResumesBySkill(String skill) async {
    try {
      final response = await _dio.get('/resumes/search?skill=$skill');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getUserResume(String userId) async {
    try {
      final response = await _dio.get('/resumes/user/$userId');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateResume(String resumeId, Map<String, dynamic> resumeData) async {
    try {
      final response = await _dio.put('/resumes/$resumeId', data: resumeData);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Resume Management API for Management role
  Future<List<Map<String, dynamic>>> getAllStudentResumes() async {
    try {
      final response = await _dio.get('/resumes/management/all');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getResumesWithATS() async {
    try {
      final response = await _dio.get('/resumes/management/with-ats');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> analyzeStudentProfilesByAI(String query) async {
    try {
      final response = await _dio.post('/resumes/management/analyze-students', data: {'query': query});
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> markResumeAsSent(String resumeId) async {
    try {
      final response = await _dio.post('/resumes/management/$resumeId/mark-sent');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Task API - matching website exactly
  Future<List<Map<String, dynamic>>> getUserTasks() async {
    try {
      print('API: Requesting user tasks from /tasks');
      final response = await _dio.get('/tasks');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      print('API: User tasks failed: $e');
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> taskData) async {
    try {
      final response = await _dio.post('/tasks', data: taskData);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> generateRoadmap(String taskId) async {
    try {
      final response = await _dio.post('/tasks/$taskId/roadmap');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateTaskStatus(
    String taskId,
    String status,
  ) async {
    try {
      final response = await _dio.put(
        '/tasks/$taskId/status',
        data: {'status': status},
      );
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Management API
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _dio.get('/management/stats');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAlumniApplications() async {
    try {
      final response = await _dio.get('/management/alumni');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> approveAlumni(String alumniId, bool approved) async {
    try {
      final response = await _dio.put(
        '/management/alumni/$alumniId/status',
        data: {'approved': approved},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Profile APIs
  Future<Map<String, dynamic>> getMyProfile() async {
    try {
      final response = await _dio.get('/students/my-profile');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> updateMyProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _dio.put(
        '/students/my-profile',
        data: profileData,
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Student Profile API - matching website exactly
  Future<Map<String, dynamic>> getStudentProfile(String userId) async {
    try {
      final response = await _dio.get('/students/profile/$userId');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getStudentAssessmentHistory([String? userId]) async {
    try {
      final endpoint = userId != null 
          ? '/students/assessment-history/$userId' 
          : '/students/my-assessment-history';
      final response = await _dio.get(endpoint);
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Professor Profile API - matching website exactly
  Future<Map<String, dynamic>> getProfessorProfile(String userId) async {
    try {
      final response = await _dio.get('/professors/profile/$userId');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getProfessorMyProfile() async {
    try {
      final response = await _dio.get('/professors/my-profile');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> updateProfessorProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _dio.put('/professors/my-profile', data: profileData);
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getTeachingStats([String? userId]) async {
    try {
      final endpoint = userId != null 
          ? '/professors/teaching-stats/$userId' 
          : '/professors/my-teaching-stats';
      final response = await _dio.get(endpoint);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Alumni Profile API - matching website exactly
  Future<Map<String, dynamic>> getAlumniFullProfile(String userId) async {
    try {
      final response = await _dio.get('/alumni/profile/$userId');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAlumniCompleteProfile(String userId) async {
    try {
      final response = await _dio.get('/alumni-profiles/complete-profile/$userId');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAlumniMyProfile() async {
    try {
      final response = await _dio.get('/alumni/my-profile');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> updateAlumniMyProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _dio.put('/alumni/my-profile', data: profileData);
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Alumni Event Management - matching website exactly
  Future<List<Map<String, dynamic>>> getPendingManagementRequests() async {
    try {
      final response = await _dio.get('/alumni/pending-requests');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> acceptManagementEventRequest(String requestId, String responseMessage) async {
    try {
      final response = await _dio.post(
        '/alumni/accept-management-request/$requestId',
        data: {'response': responseMessage},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> rejectManagementEventRequest(String requestId, String reason) async {
    try {
      final response = await _dio.post(
        '/alumni/reject-management-request/$requestId',
        data: {'reason': reason},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Attendance API
  Future<Map<String, dynamic>> getMyAttendanceSummary() async {
    try {
      final response = await _dio.get('/attendance/student/my-summary');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getStudentsForAttendance(
    String department,
    String className,
  ) async {
    try {
      final response = await _dio.get(
        '/attendance/students?department=${Uri.encodeComponent(department)}&className=$className',
      );
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> submitAttendance(Map<String, dynamic> attendanceData) async {
    try {
      final response = await _dio.post(
        '/attendance/submit',
        data: attendanceData,
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAttendanceRecords(
    String? className,
  ) async {
    try {
      final url = className != null
          ? '/attendance/professor/records?className=$className'
          : '/attendance/professor/records';
      final response = await _dio.get(url);
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Management API
  Future<Map<String, dynamic>> getManagementStats() async {
    const cacheKey = 'management_stats';

    // Try to return cached data first for faster loading
    final cachedData = _getCachedResponse<Map<String, dynamic>>(cacheKey);
    if (cachedData != null) {
      print('API: Using cached management stats');
      return cachedData;
    }

    try {
      print('API: Requesting management stats from /management/stats');
      final response = await _dio.get('/management/stats');
      print('API: Management stats response received: ${response.statusCode}');

      final data = response.data as Map<String, dynamic>? ?? {};
      _cacheResponse(cacheKey, data);
      return data;
    } catch (e) {
      print('API: Management stats failed: $e');

      // Return default data if API fails and no cache available
      final defaultData = {
        'totalStudents': 156,
        'totalProfessors': 23,
        'totalAlumni': 89,
        'pendingAlumni': 5,
        'totalAssessments': 47,
        'recentActivities': [
          {
            'id': 1,
            'type': 'user_registration',
            'description': 'Demo activity - New registration',
            'timestamp': DateTime.now()
                .subtract(const Duration(minutes: 15))
                .toIso8601String(),
          },
          {
            'id': 2,
            'type': 'assessment_completed',
            'description': 'Demo activity - Assessment completed',
            'timestamp': DateTime.now()
                .subtract(const Duration(hours: 2))
                .toIso8601String(),
          },
        ],
      };

      _cacheResponse(cacheKey, defaultData);
      return defaultData;
    }
  }

  Future<List<Map<String, dynamic>>> getPendingAlumni() async {
    try {
      final response = await _dio.get('/management/alumni');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> verifyAlumni(
    String userId,
    bool approved,
    String reason,
  ) async {
    try {
      final response = await _dio.put(
        '/management/alumni/$userId/status',
        data: {'approved': approved, 'reason': reason},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> searchStudents(String email) async {
    try {
      final response = await _dio.get(
        '/management/students/search?email=$email',
      );
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Alumni Event Request Management - matching website
  Future<List<Map<String, dynamic>>> getAllAlumniEventRequests() async {
    try {
      final response = await _dio.get('/management/alumni-event-requests');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> approveAlumniEventRequest(String requestId) async {
    try {
      final response = await _dio.post(
        '/management/alumni-event-requests/$requestId/approve',
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> rejectAlumniEventRequest(
    String requestId, {
    String? reason,
  }) async {
    try {
      final response = await _dio.post(
        '/management/alumni-event-requests/$requestId/reject',
        data: {'reason': reason},
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Management-to-Alumni Event Requests - matching website
  Future<String> requestEventFromAlumni(
    String alumniId,
    Map<String, dynamic> requestData,
  ) async {
    try {
      final response = await _dio.post(
        '/management/request-alumni-event/$alumniId',
        data: requestData,
      );
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllManagementEventRequests() async {
    try {
      final response = await _dio.get('/management/management-event-requests');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Student ATS Analysis Management - matching website
  Future<Map<String, dynamic>> getStudentATSData(String studentId) async {
    try {
      final response = await _dio.get(
        '/management/student/$studentId/ats-data',
      );
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllStudentsATS() async {
    try {
      final response = await _dio.get('/management/students/ats-data');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // AI-Powered Student Analysis - matching website
  Future<Map<String, dynamic>> analyzeStudentsBySkills(String query) async {
    try {
      final response = await _dio.post(
        '/management/ai-student-analysis',
        data: {'query': query},
      );
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> searchStudentProfiles(
    Map<String, dynamic> criteria,
  ) async {
    try {
      final response = await _dio.post(
        '/management/search-student-profiles',
        data: criteria,
      );
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getStudentAnalytics(String userId) async {
    try {
      final response = await _dio.get('/management/analytics/student/$userId');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAllStudentsAnalytics() async {
    try {
      final response = await _dio.get('/management/analytics/students');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Professor API - matching website exactly
  Future<List<Map<String, dynamic>>> getMyAssessments() async {
    const cacheKey = 'professor_assessments';

    // Try cached data first
    final cachedData = _getCachedResponse<List<Map<String, dynamic>>>(cacheKey);
    if (cachedData != null) {
      print('API: Using cached professor assessments');
      return cachedData;
    }

    try {
      print(
        'API: Requesting professor assessments from /assessments/professor',
      );
      final response = await _dio.get('/assessments/professor');

      final data = List<Map<String, dynamic>>.from(response.data ?? []);
      _cacheResponse(cacheKey, data);
      print('API: Professor assessments cached, count: ${data.length}');
      return data;
    } catch (e) {
      print('API: Professor assessments failed: $e');

      // Return demo assessments if API fails
      final defaultData = [
        {
          'id': '1',
          'title': 'Mathematics Quiz - Demo',
          'subject': 'Mathematics',
          'totalQuestions': 20,
          'duration': 60,
          'status': 'active',
          'createdAt': DateTime.now()
              .subtract(const Duration(days: 2))
              .toIso8601String(),
          'submissions': 15,
        },
        {
          'id': '2',
          'title': 'Science Assessment - Demo',
          'subject': 'Science',
          'totalQuestions': 15,
          'duration': 45,
          'status': 'draft',
          'createdAt': DateTime.now()
              .subtract(const Duration(days: 5))
              .toIso8601String(),
          'submissions': 0,
        },
      ];

      _cacheResponse(cacheKey, defaultData);
      return defaultData;
    }
  }

  Future<Map<String, dynamic>> createAssessment(
    Map<String, dynamic> assessmentData,
  ) async {
    try {
      final response = await _dio.post('/assessments', data: assessmentData);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAssessmentInsights(
    String assessmentId,
  ) async {
    try {
      final response = await _dio.get('/assessments/$assessmentId/insights');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Additional Event APIs matching website exactly
  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> eventData) async {
    try {
      final response = await _dio.post('/events', data: eventData);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> deleteEvent(String eventId) async {
    try {
      final response = await _dio.delete('/events/$eventId');
      return response.data.toString();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateEvent(String eventId, Map<String, dynamic> eventData) async {
    try {
      final response = await _dio.put('/events/$eventId', data: eventData);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Connection APIs matching website exactly
  Future<List<Map<String, dynamic>>> getMyConnections() async {
    try {
      final response = await _dio.get('/connections/my');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSentConnectionRequests() async {
    try {
      final response = await _dio.get('/connections/sent');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getConnectionSuggestions() async {
    try {
      final response = await _dio.get('/connections/suggestions');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Resume Builder APIs matching website exactly
  Future<Map<String, dynamic>> buildResume(Map<String, dynamic> resumeData) async {
    try {
      final response = await _dio.post('/resumes/build', data: resumeData);
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getResumeTemplates() async {
    try {
      final response = await _dio.get('/resumes/templates');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> previewResume(String resumeId) async {
    try {
      final response = await _dio.get('/resumes/$resumeId/preview');
      return response.data ?? {};
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> downloadResume(String resumeId, String format) async {
    try {
      final response = await _dio.get('/resumes/$resumeId/download?format=$format');
      return response.data['downloadUrl'] ?? '';
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      // Enhanced error handling matching website patterns
      print('API Error - Status: ${error.response?.statusCode}');
      print('API Error - Data: ${error.response?.data}');
      print('API Error - Message: ${error.message}');

      if (error.response?.data != null) {
        if (error.response!.data is String) {
          return error.response!.data;
        } else if (error.response!.data is Map) {
          final data = error.response!.data as Map<String, dynamic>;
          return data['message'] ??
              data['error'] ??
              data['details'] ??
              'An error occurred';
        }
      }

      // Handle specific status codes
      switch (error.response?.statusCode) {
        case 400:
          return 'Bad request. Please check your input.';
        case 401:
          return 'Authentication required. Please log in.';
        case 403:
          return 'Access denied. You don\'t have permission.';
        case 404:
          return 'Resource not found.';
        case 500:
          return 'Server error. Please try again later.';
        default:
          return error.message ?? 'Network error occurred';
      }
    }
    return error.toString();
  }
}
