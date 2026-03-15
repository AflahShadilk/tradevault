import '../../domain/entities/journal_entry.dart';

class JournalEntryModel {
  static JournalEntry fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      tradeId: json['trade_id'] as String,
      notes: json['notes'] as String?,
      emotion: json['emotion'] != null
          ? TradeEmotion.values.byName(json['emotion'] as String)
          : null,
      screenshotUrls: (json['screenshot_urls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static Map<String, dynamic> toJson(JournalEntry entry) {
    return {
      'trade_id': entry.tradeId,
      'notes': entry.notes,
      'emotion': entry.emotion?.name,
      'screenshot_urls': entry.screenshotUrls,
    };
  }
}
