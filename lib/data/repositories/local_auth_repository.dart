import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/id_generator.dart';
import '../local/database_helper.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';

const String _sessionKey = 'session_user_id';

class LocalAuthRepository implements AuthRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw AuthException('An account with this email already exists.');
    }

    final user = UserModel(
      id: IdGenerator.generate(),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hash(password),
      createdAt: DateTime.now().toIso8601String(),
    );

    await db.insert('users', user.toMap());
    await _persistSession(user.id);
    return user;
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw AuthException('No account found for that email.');
    }

    final user = UserModel.fromMap(rows.first);
    if (user.passwordHash != _hash(password)) {
      throw AuthException('Incorrect password.');
    }

    await _persistSession(user.id);
    return user;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final db = await _dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw AuthException('No account found for that email.');
    }

    await db.update(
      'users',
      {'password_hash': _hash(newPassword)},
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
  }

  @override
  Future<UserModel?> getUserById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<UserModel> updateProfile({
    required String userId,
    required String name,
  }) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [userId],
    );
    final updated = await getUserById(userId);
    if (updated == null) {
      throw AuthException('User not found after update.');
    }
    return updated;
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  @override
  Future<String?> getPersistedSessionUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  Future<void> _persistSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, userId);
  }
}
