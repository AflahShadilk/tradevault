import '../../domain/entities/monthly_goal.dart';

class MonthlyGoalModel {
  static MonthlyGoal fromJson(Map<String, dynamic> json) {
    return MonthlyGoal(
      id: json['id'] as String,
      accountId: json['account_id'] as String,
      year: json['year'] as int,
      month: json['month'] as int,
      targetPnl: (json['target_pnl'] as num).toDouble(),
    );
  }

  static Map<String, dynamic> toJson(MonthlyGoal goal) {
    return {
      'account_id': goal.accountId,
      'year': goal.year,
      'month': goal.month,
      'target_pnl': goal.targetPnl,
    };
  }
}
