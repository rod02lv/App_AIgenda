// lib/features/ai_chat/data/data_source/ai_chat_history_local_data_source.dart
//
// Chat history is device-local only — the AI docs don't expose any
// "list past conversations" endpoint yet. Uses plain SharedPreferences +
// JSON, same simple approach as LocaleCubit, not a database.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_chat_session_model.dart';

class AiChatHistoryLocalDataSource {
  static const _kKey = 'ai_chat_sessions';
  static const _kMaxSessions = 30; // keep SharedPreferences light

  /// Newest first.
  Future<List<AiChatSessionModel>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final list = json.decode(raw) as List<dynamic>;
      final sessions = list
          .map((e) => AiChatSessionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return sessions;
    } catch (_) {
      // Corrupted local data shouldn't crash the chat screen — just
      // start fresh instead.
      return [];
    }
  }

  /// Upserts [session] (replaces any existing entry with the same id)
  /// and trims the list down to [_kMaxSessions] most recent.
  Future<void> saveSession(AiChatSessionModel session) async {
    final sessions = await loadSessions();
    sessions.removeWhere((s) => s.id == session.id);
    sessions.insert(0, session);
    if (sessions.length > _kMaxSessions) {
      sessions.removeRange(_kMaxSessions, sessions.length);
    }
    await _persist(sessions);
  }

  Future<void> deleteSession(String id) async {
    final sessions = await loadSessions();
    sessions.removeWhere((s) => s.id == id);
    await _persist(sessions);
  }

  Future<void> _persist(List<AiChatSessionModel> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kKey, json.encode(sessions.map((s) => s.toJson()).toList()));
  }
}
