import '../entities/trade.dart';

abstract class TradeRepository {
  Future<List<Trade>> getTrades({String? accountId, DateTime? startDate, DateTime? endDate});
  Future<Trade> getTradeById(String tradeId);
  Future<Trade> addTrade(Trade trade);
  Future<void> updateTrade(Trade trade);
  Future<void> deleteTrade(String tradeId);
  Stream<List<Trade>> watchTrades({String? accountId});
  
  // Importers
  Future<int> importFromCsv(String accountId, String csvData, String platform);
}
