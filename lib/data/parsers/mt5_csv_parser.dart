import 'package:csv/csv.dart';
import '../models/trade_model.dart';
import '../../domain/entities/trade.dart';

// Handles the full lifecycle of parsing an MT5 Statement.csv export into
// a list of Trade entities. Balance lines and non-trade rows are filtered.
class MT5CsvParser {
  List<Trade> parse(String csvContent, String accountId) {
    final rows = const CsvToListConverter(eol: '\n').convert(csvContent);
    if (rows.isEmpty) return [];

    final headers = rows.first.map((h) => h.toString().trim()).toList();

    return rows
        .skip(1)
        .where(_isClosedTradeRow)
        .map((row) {
          final map = Map<String, String>.fromIterables(
            headers,
            row.map((v) => v.toString()),
          );
          return TradeModel.fromCsvRow(map, accountId);
        })
        .toList();
  }

  // MT5 exports include balance top-up lines (type 6) and other non-trade
  // rows — we only care about actual buy/sell entries
  bool _isClosedTradeRow(List<dynamic> row) {
    if (row.length < 4) return false;
    final type = row[2].toString().trim().toLowerCase();
    return type == '0' || type == '1';
  }
}
