import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/trade.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/strategy_tag.dart';
import '../../domain/entities/monthly_goal.dart';
import '../../domain/entities/user_profile.dart';
import '../models/trade_model.dart';
import '../models/account_model.dart';
import '../models/journal_entry_model.dart';
import '../models/strategy_tag_model.dart';
import '../models/monthly_goal_model.dart';

// Thin wrapper around Supabase client calls — keeps raw HTTP/Postgrest
// logic out of repository implementations
class SupabaseDataSource {
  final SupabaseClient _client;

  SupabaseDataSource(this._client);

  // ── Auth ──────────────────────────────────────────────────────────

  String? get currentUserId => _client.auth.currentUser?.id;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithGoogle() async {
    return await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.tradevault://callback',
    ).then((_) => _client.auth.currentSession != null
        ? AuthResponse(session: _client.auth.currentSession)
        : throw Exception('Google sign-in failed'));
  }

  Future<void> signOut() => _client.auth.signOut();

  // ── Profiles ──────────────────────────────────────────────────────

  Future<UserProfile?> getProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return UserProfile(
      id: data['id'] as String,
      displayName: data['display_name'] as String?,
      currency: data['currency'] as String? ?? 'USD',
      theme: data['theme'] as String? ?? 'dark',
      createdAt: DateTime.parse(data['created_at'] as String),
    );
  }

  // ── Accounts ──────────────────────────────────────────────────────

  Future<List<Account>> getAccounts(String userId) async {
    final data = await _client
        .from('accounts')
        .select()
        .eq('user_id', userId)
        .order('created_at');
    return data.map((e) => AccountModel.fromJson(e)).toList();
  }

  Future<Account> createAccount(Map<String, dynamic> json) async {
    final data = await _client.from('accounts').insert(json).select().single();
    return AccountModel.fromJson(data);
  }

  Future<void> updateAccount(String id, Map<String, dynamic> json) async {
    await _client.from('accounts').update(json).eq('id', id);
  }

  Future<void> deleteAccount(String id) async {
    await _client.from('accounts').delete().eq('id', id);
  }

  // ── Trades ────────────────────────────────────────────────────────

  Future<List<Trade>> getTrades({
    String? accountId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var query = _client.from('trades').select();
    if (accountId != null) query = query.eq('account_id', accountId);
    if (startDate != null) {
      query = query.gte('open_time', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('open_time', endDate.toIso8601String());
    }
    final data = await query.order('open_time', ascending: false);
    return data.map((e) => TradeModel.fromJson(e)).toList();
  }

  Future<Trade> getTradeById(String tradeId) async {
    final data =
        await _client.from('trades').select().eq('id', tradeId).single();
    return TradeModel.fromJson(data);
  }

  Future<Trade> insertTrade(Map<String, dynamic> json) async {
    final data = await _client.from('trades').insert(json).select().single();
    return TradeModel.fromJson(data);
  }

  Future<void> upsertTrades(List<Map<String, dynamic>> trades) async {
    await _client
        .from('trades')
        .upsert(trades, onConflict: 'account_id,ticket_id');
  }

  Future<void> updateTrade(String id, Map<String, dynamic> json) async {
    await _client.from('trades').update(json).eq('id', id);
  }

  Future<void> deleteTrade(String id) async {
    await _client.from('trades').delete().eq('id', id);
  }

  // ── Journal Entries ───────────────────────────────────────────────

  Future<JournalEntry?> getJournalEntry(String tradeId) async {
    final data = await _client
        .from('journal_entries')
        .select()
        .eq('trade_id', tradeId)
        .maybeSingle();
    if (data == null) return null;
    return JournalEntryModel.fromJson(data);
  }

  Future<JournalEntry> upsertJournalEntry(Map<String, dynamic> json) async {
    final data = await _client
        .from('journal_entries')
        .upsert(json, onConflict: 'trade_id')
        .select()
        .single();
    return JournalEntryModel.fromJson(data);
  }

  // ── Strategy Tags ─────────────────────────────────────────────────

  Future<List<StrategyTag>> getStrategyTags(String userId) async {
    final data = await _client
        .from('strategy_tags')
        .select()
        .eq('user_id', userId);
    return data.map((e) => StrategyTagModel.fromJson(e)).toList();
  }

  Future<StrategyTag> createStrategyTag(Map<String, dynamic> json) async {
    final data =
        await _client.from('strategy_tags').insert(json).select().single();
    return StrategyTagModel.fromJson(data);
  }

  Future<void> deleteStrategyTag(String id) async {
    await _client.from('strategy_tags').delete().eq('id', id);
  }

  // ── Trade Tags ────────────────────────────────────────────────────

  Future<void> addTagToTrade(String tradeId, String tagId) async {
    await _client
        .from('trade_tags')
        .insert({'trade_id': tradeId, 'tag_id': tagId});
  }

  Future<void> removeTagFromTrade(String tradeId, String tagId) async {
    await _client
        .from('trade_tags')
        .delete()
        .eq('trade_id', tradeId)
        .eq('tag_id', tagId);
  }

  Future<List<StrategyTag>> getTagsForTrade(String tradeId) async {
    final data = await _client
        .from('trade_tags')
        .select('tag_id, strategy_tags(*)')
        .eq('trade_id', tradeId);
    return data
        .map((e) => StrategyTagModel.fromJson(
            e['strategy_tags'] as Map<String, dynamic>))
        .toList();
  }

  // ── Monthly Goals ─────────────────────────────────────────────────

  Future<List<MonthlyGoal>> getMonthlyGoals(String accountId) async {
    final data = await _client
        .from('monthly_goals')
        .select()
        .eq('account_id', accountId);
    return data.map((e) => MonthlyGoalModel.fromJson(e)).toList();
  }

  Future<MonthlyGoal> upsertMonthlyGoal(Map<String, dynamic> json) async {
    final data = await _client
        .from('monthly_goals')
        .upsert(json, onConflict: 'account_id,year,month')
        .select()
        .single();
    return MonthlyGoalModel.fromJson(data);
  }

  // ── Storage ───────────────────────────────────────────────────────

  Future<String> uploadScreenshot(String path, Uint8List bytes) async {
    await _client.storage.from('screenshots').uploadBinary(path, bytes);
    return _client.storage.from('screenshots').getPublicUrl(path);
  }

  Future<void> deleteScreenshot(String path) async {
    await _client.storage.from('screenshots').remove([path]);
  }
}
