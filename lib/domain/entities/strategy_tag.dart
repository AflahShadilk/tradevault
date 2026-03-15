import 'package:freezed_annotation/freezed_annotation.dart';

part 'strategy_tag.freezed.dart';
part 'strategy_tag.g.dart';

@freezed
class StrategyTag with _$StrategyTag {
  const factory StrategyTag({
    required String id,
    required String userId,
    required String label,
    required String color,
  }) = _StrategyTag;

  factory StrategyTag.fromJson(Map<String, dynamic> json) => _$StrategyTagFromJson(json);
}
