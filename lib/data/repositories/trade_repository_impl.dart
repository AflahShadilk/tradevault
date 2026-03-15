import '../../domain/entities/trade.dart';
import '../../domain/repositories/trade_repository.dart';
import '../models/trade_model.dart';
import '../parsers/mt5_csv_parser.dart';
import '../remote/supabase_data_source.dart';

class TradeRepositoryImpl implements TradeRepository {
  final SupabaseDataSource _dataSource;
  final MT5CsvParser _csvParser;

  TradeRepositoryImpl(this._dataSource, this._csvParser);

  @override
  Future<List<Trade>> getTrades({
    String? accountId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _dataSource.getTrades(
      accountId: accountId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<Trade> getTradeById(String tradeId) {
    return _dataSource.getTradeById(tradeId);
  }

  @override
  Future<Trade> addTrade(Trade trade) {
    return _dataSource.insertTrade(TradeModel.toJson(trade));
  }

  @override
  Future<void> updateTrade(Trade trade) {
    return _dataSource.updateTrade(trade.id, TradeModel.toJson(trade));
  }

  @override
  Future<void> deleteTrade(String tradeId) {
    return _dataSource.deleteTrade(tradeId);
  }

  @override
  Stream<List<Trade>> watchTrades({String? accountId}) async* {
    yield await getTrades(accountId: accountId);
  }

  @override
  Future<int> importFromCsv(
      String accountId, String csvData, String platform) async {
    final trades = _csvParser.parse(csvData, accountId);
    if (trades.isEmpty) return 0;

    final jsonList = trades.map((t) => TradeModel.toJson(t)).toList();

    // Duplicate ticket IDs are silently skipped via upsert
    await _dataSource.upsertTrades(jsonList);
    return trades.length;
  }
}
