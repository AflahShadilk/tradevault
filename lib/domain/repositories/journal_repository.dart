import '../entities/journal_entry.dart';
import '../entities/strategy_tag.dart';


abstract class JournalRepository {
  Future<JournalEntry?> getJournalEntry(String tradeId);
  Future<JournalEntry> saveJournalEntry(JournalEntry entry);
  Future<void> attachScreenshot(String tradeId, String filePath);
  Future<void> removeScreenshot(String tradeId, String fileUrl);

  // Strategy Tags
  Future<List<StrategyTag>> getStrategyTags();
  Future<StrategyTag> createStrategyTag(StrategyTag tag);
  Future<void> deleteStrategyTag(String tagId);
  
  // Trade Tags
  Future<void> addTagToTrade(String tradeId, String tagId);
  Future<void> removeTagFromTrade(String tradeId, String tagId);
  Future<List<StrategyTag>> getTagsForTrade(String tradeId);
}
