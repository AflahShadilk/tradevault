import '../../domain/entities/account.dart';

class AccountModel {
  static Account fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      label: json['label'] as String,
      broker: json['broker'] as String?,
      startingBalance: (json['starting_balance'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  static Map<String, dynamic> toJson(Account account) {
    return {
      'id': account.id,
      'user_id': account.userId,
      'label': account.label,
      'broker': account.broker,
      'starting_balance': account.startingBalance,
      'currency': account.currency,
    };
  }
}
