import 'dart:io';
import 'package:uuid/uuid.dart';

import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/strategy_tag.dart';
import '../../domain/repositories/journal_repository.dart';
import '../models/journal_entry_model.dart';
import '../models/strategy_tag_model.dart';
import '../remote/supabase_data_source.dart';

class JournalRepositoryImpl implements JournalRepository {
  final SupabaseDataSource _dataSource;

  JournalRepositoryImpl(this._dataSource);

  @override
  Future<JournalEntry?> getJournalEntry(String tradeId) {
    return _dataSource.getJournalEntry(tradeId);
  }

  @override
  Future<JournalEntry> saveJournalEntry(JournalEntry entry) {
    return _dataSource.upsertJournalEntry(JournalEntryModel.toJson(entry));
  }

  @override
  Future<void> attachScreenshot(String tradeId, String filePath) async {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final ext = filePath.split('.').last;
    final storagePath =
        'trades/$tradeId/${const Uuid().v4()}.$ext';

    final publicUrl = await _dataSource.uploadScreenshot(storagePath, bytes);

    final existing = await _dataSource.getJournalEntry(tradeId);
    final urls = [...(existing?.screenshotUrls ?? []), publicUrl];

    await _dataSource.upsertJournalEntry({
      'trade_id': tradeId,
      'screenshot_urls': urls,
    });
  }

  @override
  Future<void> removeScreenshot(String tradeId, String fileUrl) async {
    // Extract storage path from the public URL
    final uri = Uri.parse(fileUrl);
    final storagePath = uri.pathSegments
        .skipWhile((s) => s != 'screenshots')
        .skip(1)
        .join('/');

    await _dataSource.deleteScreenshot(storagePath);

    final existing = await _dataSource.getJournalEntry(tradeId);
    if (existing == null) return;

    final urls = existing.screenshotUrls.where((u) => u != fileUrl).toList();
    await _dataSource.upsertJournalEntry({
      'trade_id': tradeId,
      'screenshot_urls': urls,
    });
  }

  // ── Strategy Tags ─────────────────────────────────────────────────

  @override
  Future<List<StrategyTag>> getStrategyTags() async {
    final userId = _dataSource.currentUserId;
    if (userId == null) return [];
    return _dataSource.getStrategyTags(userId);
  }

  @override
  Future<StrategyTag> createStrategyTag(StrategyTag tag) {
    return _dataSource.createStrategyTag(StrategyTagModel.toJson(tag));
  }

  @override
  Future<void> deleteStrategyTag(String tagId) {
    return _dataSource.deleteStrategyTag(tagId);
  }

  @override
  Future<void> addTagToTrade(String tradeId, String tagId) {
    return _dataSource.addTagToTrade(tradeId, tagId);
  }

  @override
  Future<void> removeTagFromTrade(String tradeId, String tagId) {
    return _dataSource.removeTagFromTrade(tradeId, tagId);
  }

  @override
  Future<List<StrategyTag>> getTagsForTrade(String tradeId) {
    return _dataSource.getTagsForTrade(tradeId);
  }
}
