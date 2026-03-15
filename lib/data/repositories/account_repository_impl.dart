import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../models/account_model.dart';
import '../remote/supabase_data_source.dart';

class AccountRepositoryImpl implements AccountRepository {
  final SupabaseDataSource _dataSource;

  AccountRepositoryImpl(this._dataSource);

  @override
  Future<List<Account>> getAccounts() async {
    final userId = _dataSource.currentUserId;
    if (userId == null) return [];
    return _dataSource.getAccounts(userId);
  }

  @override
  Future<Account> createAccount(Account account) {
    return _dataSource.createAccount(AccountModel.toJson(account));
  }

  @override
  Future<void> updateAccount(Account account) {
    return _dataSource.updateAccount(account.id, AccountModel.toJson(account));
  }

  @override
  Future<void> deleteAccount(String accountId) {
    return _dataSource.deleteAccount(accountId);
  }

  @override
  Stream<List<Account>> watchAccounts() async* {
    yield await getAccounts();
  }
}
