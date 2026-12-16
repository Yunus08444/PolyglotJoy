import 'dart:async';

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  User? _user;
  String? _error;
  final Completer<void> _ready = Completer<void>();

  AuthProvider({AuthService? authService})
    : _authService = authService ?? AuthService();

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  User? get user => _user;
  String? get error => _error;

  /// Completes after the first [tryAutoLogin], successful or not.
  Future<void> get ready => _ready.future;

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.initialize();
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        _isAuthenticated = false;
        _user = null;
        _isLoading = false;
        if (!_ready.isCompleted) _ready.complete();
        notifyListeners();
        return;
      }

      final userJson = await _authService.getCurrentUser();
      if (userJson != null && userJson.isNotEmpty) {
        _user = User.fromJson(userJson);
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
        _user = null;
      }
    } catch (e) {
      debugPrint('Error in tryAutoLogin: $e');
      _isAuthenticated = false;
      _user = null;
    } finally {
      _isLoading = false;
      if (!_ready.isCompleted) _ready.complete();
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.login(email, password);

      final profile = await _authService.getCurrentUser();
      if (profile != null && profile.isNotEmpty) {
        _user = User.fromJson(profile);
        _isAuthenticated = true;
      } else {
        _error = 'Не удалось получить профиль';
        _isAuthenticated = false;
      }
    } catch (e) {
      debugPrint('Ошибка логина: $e');
      _error = e.toString();
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(
    String username,
    String email,
    String password, {
    String? firstName,
    String? lastName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.register(
        username,
        email,
        password,
        firstName: firstName,
        lastName: lastName,
      );

      await login(email, password);
    } catch (e) {
      debugPrint('Ошибка регистрации: $e');
      _error = e.toString();
      _isAuthenticated = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _user = null;
    _isAuthenticated = false;

    _isLoading = false;
    notifyListeners();
  }
}
