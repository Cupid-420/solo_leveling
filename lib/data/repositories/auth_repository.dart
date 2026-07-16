import '../models/user_model.dart';

/// Thrown for any auth failure (wrong password, duplicate email, etc.)
/// with a message that's safe to show directly in the UI.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// Contract for authentication + user profile storage.
///
/// Phase 1 ships [LocalAuthRepository], which implements this against
/// the on-device SQLite database. To move to Firebase later, write a
/// `FirebaseAuthRepository implements AuthRepository` and swap the one
/// line in main.dart that constructs it - no screen or provider needs
/// to change, because they only ever talk to this interface.
abstract class AuthRepository {
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> login({
    required String email,
    required String password,
  });

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<UserModel?> getUserById(String id);

  Future<UserModel> updateProfile({
    required String userId,
    required String name,
  });

  Future<void> logout();

  /// Returns the previously logged-in user's id, if any, so the app
  /// can skip straight to the dashboard on next launch.
  Future<String?> getPersistedSessionUserId();
}
