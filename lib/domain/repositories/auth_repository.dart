import '../entities/user_profile.dart';

abstract class AuthRepository {
  Future<UserProfile?> getCurrentUser();
  Future<void> signInWithGoogle();
  Future<void> signOut();
  Stream<UserProfile?> authStateChanges();
}
