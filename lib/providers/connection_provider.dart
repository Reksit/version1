import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

class ConnectionNotifier extends StateNotifier<ConnectionState> {
  ConnectionNotifier() : super(ConnectionState.initial());
  
  final ApiService _apiService = ApiService();
  
  Future<void> loadConnections() async {
    try {
      state = state.copyWith(loading: true);
      final connections = await _apiService.getMyConnections();
      state = state.copyWith(
        connections: connections,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> loadConnectionRequests() async {
    try {
      final requests = await _apiService.getPendingConnectionRequests();
      state = state.copyWith(pendingRequests: requests);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> loadSentRequests() async {
    try {
      final sentRequests = await _apiService.getSentConnectionRequests();
      state = state.copyWith(sentRequests: sentRequests);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> sendConnectionRequest(String userId, String message) async {
    try {
      state = state.copyWith(sending: true);
      await _apiService.sendConnectionRequest(userId, message);
      await loadSentRequests(); // Refresh sent requests
      state = state.copyWith(sending: false);
    } catch (e) {
      state = state.copyWith(
        sending: false,
        error: e.toString(),
      );
    }
  }
  
  Future<void> acceptConnectionRequest(String requestId) async {
    try {
      await _apiService.acceptConnectionRequest(requestId);
      await loadConnectionRequests();
      await loadConnections();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> rejectConnectionRequest(String requestId) async {
    try {
      await _apiService.rejectConnectionRequest(requestId);
      await loadConnectionRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  
  Future<void> discoverUsers() async {
    try {
      state = state.copyWith(discovering: true);
      final users = await _apiService.getAllUsers();
      state = state.copyWith(
        suggestedConnections: users,
        discovering: false,
      );
    } catch (e) {
      state = state.copyWith(
        discovering: false,
        error: e.toString(),
      );
    }
  }
}

class ConnectionState {
  final List<Map<String, dynamic>> connections;
  final List<Map<String, dynamic>> pendingRequests;
  final List<Map<String, dynamic>> sentRequests;
  final List<Map<String, dynamic>> suggestedConnections;
  final bool loading;
  final bool sending;
  final bool discovering;
  final String? error;
  
  ConnectionState({
    required this.connections,
    required this.pendingRequests,
    required this.sentRequests,
    required this.suggestedConnections,
    required this.loading,
    required this.sending,
    required this.discovering,
    this.error,
  });
  
  ConnectionState.initial()
      : connections = [],
        pendingRequests = [],
        sentRequests = [],
        suggestedConnections = [],
        loading = false,
        sending = false,
        discovering = false,
        error = null;
  
  ConnectionState copyWith({
    List<Map<String, dynamic>>? connections,
    List<Map<String, dynamic>>? pendingRequests,
    List<Map<String, dynamic>>? sentRequests,
    List<Map<String, dynamic>>? suggestedConnections,
    bool? loading,
    bool? sending,
    bool? discovering,
    String? error,
  }) {
    return ConnectionState(
      connections: connections ?? this.connections,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      sentRequests: sentRequests ?? this.sentRequests,
      suggestedConnections: suggestedConnections ?? this.suggestedConnections,
      loading: loading ?? this.loading,
      sending: sending ?? this.sending,
      discovering: discovering ?? this.discovering,
      error: error ?? this.error,
    );
  }
}

final connectionProvider = StateNotifierProvider<ConnectionNotifier, ConnectionState>((ref) {
  return ConnectionNotifier();
});