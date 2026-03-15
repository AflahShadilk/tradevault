import '../../domain/entities/strategy_tag.dart';

class StrategyTagModel {
  static StrategyTag fromJson(Map<String, dynamic> json) {
    return StrategyTag(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      label: json['label'] as String,
      color: json['color'] as String,
    );
  }

  static Map<String, dynamic> toJson(StrategyTag tag) {
    return {
      'user_id': tag.userId,
      'label': tag.label,
      'color': tag.color,
    };
  }
}
