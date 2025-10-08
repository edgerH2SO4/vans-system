import 'package:flutter/material.dart';
import 'package:campus_timetable_app/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  bool _isLoading = false;
  String? _error;

  String? _userName;
  String? _role;

  // Getters for user data
  String? get userName => _userName;
  String? get role => _role;

  AuthProvider({required AuthService authService}) : _authService = authService;

  bool get isLoading => _isLoading;
  String? get error => _error;

  get user => null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _authService.login(email, password);
      if (!success) {
        _error = 'Invalid email or password';
        return false;
      }

      // Fetch user data (username, role) after successful login
      final userData = await _authService.getUserData();
      if (userData != null) {
        _userName = userData['name']; 
        _role = userData['role'];      
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Login failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  

  Future<bool> register(String name, String email, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _authService.register(name, email, password, role);
      if (!success) {
        _error = 'Registration failed';
        return false;
      }

      // Optionally, you can also fetch the user data on successful registration
      return true;
    } catch (e) {
      _error = 'Registration failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> isLoggedIn() async {
    return await _authService.isLoggedIn();
  }

  Future<void> logout() async {
    await _authService.logout();
    _userName = null;
    _role = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> getUserData() async {
    return await _authService.getUserData();
  }
}
