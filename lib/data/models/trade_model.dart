import 'package:intl/intl.dart';
import '../../domain/entities/trade.dart';

// Bridges the domain Trade entity with Supabase JSON and MT5 CSV row formats
class TradeModel {
  static const _mt5DateFormat = 'yyyy.MM.dd HH:mm:ss';

  static Trade fromJson(Map<String, dynamic> json) {
    return Trade(
      id: json['id'] as String,
      accountId: json['account_id'] as String,
      ticketId: json['ticket_id'] as int,
      symbol: json['symbol'] as String,
      direction: TradeDirection.values.byName(json['direction'] as String),
      volume: (json['volume'] as num).toDouble(),
      openPrice: (json['open_price'] as num).toDouble(),
      closePrice: (json['close_price'] as num).toDouble(),
      openTime: DateTime.parse(json['open_time'] as String),
      closeTime: DateTime.parse(json['close_time'] as String),
      profit: (json['profit'] as num).toDouble(),
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      swap: (json['swap'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  static Map<String, dynamic> toJson(Trade trade) {
    return {
      'id': trade.id,
      'account_id': trade.accountId,
      'ticket_id': trade.ticketId,
      'symbol': trade.symbol,
      'direction': trade.direction.name,
      'volume': trade.volume,
      'open_price': trade.openPrice,
      'close_price': trade.closePrice,
      'open_time': trade.openTime.toIso8601String(),
      'close_time': trade.closeTime.toIso8601String(),
      'profit': trade.profit,
      'commission': trade.commission,
      'swap': trade.swap,
    };
  }

  // MT5 exports type 0 for buy, 1 for sell — balance top-ups use type 6
  // and are filtered before reaching this method
  static Trade fromCsvRow(Map<String, String> row, String accountId) {
    final dateFormat = DateFormat(_mt5DateFormat);
    return Trade(
      id: '',
      accountId: accountId,
      ticketId: int.parse(row['Ticket']!.trim()),
      symbol: row['Item']!.trim(),
      direction: row['Type']!.trim() == '0' ? TradeDirection.buy : TradeDirection.sell,
      volume: double.parse(row['Volume']!.trim()),
      openPrice: double.parse(row['Open Price']!.trim()),
      closePrice: double.parse(row['Close Price']!.trim()),
      openTime: dateFormat.parse(row['Open Time']!.trim()),
      closeTime: dateFormat.parse(row['Close Time']!.trim()),
      profit: _parseDecimal(row['Profit'] ?? '0'),
      commission: _parseDecimal(row['Commission'] ?? '0'),
      swap: _parseDecimal(row['Swap'] ?? '0'),
      createdAt: DateTime.now(),
    );
  }

  // Strip currency symbols MT5 might inject depending on account currency
  static double _parseDecimal(String raw) {
    return double.parse(raw.replaceAll(RegExp(r'[^\d.\-]'), ''));
  }
}
