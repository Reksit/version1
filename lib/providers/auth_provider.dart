import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _loading = false;
  
  User? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null && _token != null;
  
  final ApiService _apiService = ApiService();
  
  AuthProvider() {
    _loadStoredAuth();
  }
  
  Future<void> _loadStoredAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString('token');
      final storedUser = prefs.getString('user');
      
      if (storedToken != null && storedUser != null) {
        _token = storedToken;
        _user = User.fromJson(jsonDecode(storedUser));
        notifyListeners();
      }
    } catch (e) {
      print('Error loading stored auth: $e');
    }
  }
  
  Future<void> login(String email, String password) async {
    try {
      _loading = true;
      notifyListeners();
      
      final response = await _apiService.login(email, password);
      
      _user = response.user;
      _token = response.accessToken;
      
      // Store in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await prefs.setString('user', jsonEncode(_user!.toJson()));
      
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }
  
  Future<void> register(Map<String, dynamic> userData) async {
    try {
      _loading = true;
      notifyListeners();
      
      await _apiService.register(userData);
      
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }
  
  Future<void> verifyOTP(String email, String otp) async {
    try {
      _loading = true;
      notifyListeners();
      
      await _apiService.verifyOTP(email, otp);
      
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }
  
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('user');
      
      _user = null;
      _token = null;
      notifyListeners();
    } catch (e) {
      print('Error during logout: $e');
    }
  }
  
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await _apiService.changePassword(currentPassword, newPassword);
      // Password change successful
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> resendOTP(String email) async {
    try {
      _loading = true;
      notifyListeners();
      
      await _apiService.resendOTP(email);
      
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }
}