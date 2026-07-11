// lib/features/ai_chat/data/models/ai_chat_response_model.dart

import '../../../../core/network/api_keys.dart';

class AiChatResponseModel {
  final String message;
  final String model;
  final num processingTime;
  final List<dynamic> tasks;
  final List<dynamic> notes;
  final List<dynamic> workspaces;
  final List<dynamic> toolEvents;

  const AiChatResponseModel({
    required this.message,
    required this.model,
    required this.processingTime,
    required this.tasks,
    required this.notes,
    required this.workspaces,
    required this.toolEvents,
  });

  /// ⚠️ tasks/notes/workspaces/toolEvents are kept as `List<dynamic>` on
  /// purpose. Per the AI docs, Agent Actions (auto-creating tasks) and
  /// Agent Complex (reading/analyzing tables) are NOT operational yet —
  /// these fields always come back as `[]` right now. Once the backend
  /// starts populating them with real objects, give each one a proper
  /// model (e.g. AiTaskSuggestionModel) instead of dynamic.
  factory AiChatResponseModel.fromJson(Map<String, dynamic> json) {
    return AiChatResponseModel(
      message: json[ApiKeys.aiChatMessage]?.toString() ?? '',
      model: json[ApiKeys.aiModel]?.toString() ?? '',
      processingTime: (json[ApiKeys.aiProcessingTime] as num?) ?? 0,
      tasks: (json[ApiKeys.aiTasks] as List?) ?? const [],
      notes: (json[ApiKeys.aiNotes] as List?) ?? const [],
      workspaces: (json[ApiKeys.aiWorkspaces] as List?) ?? const [],
      toolEvents: (json[ApiKeys.aiToolEvents] as List?) ?? const [],
    );
  }
}
