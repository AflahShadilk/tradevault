import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../remote/supabase_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<UserProfile?> getCurrentUser() async {
    final userId = _dataSource.currentUserId;
    if (userId == null) return null;
    return _dataSource.getProfile(userId);
  }

  @override
  Future<void> signInWithGoogle() async {
    await _dataSource.signInWithGoogle();
  }

  @override
  Future<void> signOut() async {
    await _dataSource.signOut();
  }

  @override
  Stream<UserProfile?> authStateChanges() {
    return _dataSource.authStateChanges.asyncMap((state) async {
      final user = state.session?.user;
      if (user == null) return null;
      return _dataSource.getProfile(user.id);
    });
  }
}
