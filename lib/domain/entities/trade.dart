import 'package:freezed_annotation/freezed_annotation.dart';

part 'trade.freezed.dart';
part 'trade.g.dart';

@freezed
class Trade with _$Trade {
  const factory Trade({
    required String id,
    required String accountId,
    required int ticketId,
    required String symbol,
    required TradeDirection direction,
    required double volume,
    required double openPrice,
    required double closePrice,
    required DateTime openTime,
    required DateTime closeTime,
    required double profit,
    @Default(0.0) double commission,
    @Default(0.0) double swap,
    required DateTime createdAt,
  }) = _Trade;

  factory Trade.fromJson(Map<String, dynamic> json) => _$TradeFromJson(json);
}

enum TradeDirection { buy, sell }
