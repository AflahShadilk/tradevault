import 'package:freezed_annotation/freezed_annotation.dart';

part 'monthly_goal.freezed.dart';
part 'monthly_goal.g.dart';

@freezed
class MonthlyGoal with _$MonthlyGoal {
  const factory MonthlyGoal({
    required String id,
    required String accountId,
    required int year,
    required int month,
    required double targetPnl,
  }) = _MonthlyGoal;

  factory MonthlyGoal.fromJson(Map<String, dynamic> json) => _$MonthlyGoalFromJson(json);
}
