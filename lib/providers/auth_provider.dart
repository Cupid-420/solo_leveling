import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

/// Central source of truth for "who is logged in". Every screen that
/// needs the current user (dashboard, tasks, habits, goals, profile)
/// reads it from here via Provider.of/context.watch, rather than each
/// screen managing its own auth state.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider(this._repository);

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Called once at app startup to silently restore a previous
  /// session, so the user doesn't have to log in every launch.
  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();
    try {
      final userId = await _repository.getPersistedSessionUserId();
      if (userId != null) {
        _currentUser = await _repository.getUserById(userId);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) => _runAuthAction(() => _repository.signUp(
        name: name,
        email: email,
        password: password,
      ));

  Future<bool> login({
    required String email,
    required String password,
  }) => _runAuthAction(() => _repository.login(email: email, password: password));

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.resetPassword(email: email, newPassword: newPassword);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({required String name}) async {
    if (_currentUser == null) return false;
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _repository.updateProfile(
        userId: _currentUser!.id,
        name: name,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    notifyListeners();
  }

  /// Shared runner for signUp/login: both set the current user on
  /// success and surface an AuthException message on failure.
  Future<bool> _runAuthAction(Future<UserModel> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await action();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
