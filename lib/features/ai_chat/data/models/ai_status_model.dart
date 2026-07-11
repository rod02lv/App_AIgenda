// lib/features/ai_chat/data/models/ai_status_model.dart

import '../../../../core/network/api_keys.dart';

class AiStatusModel {
  final String status;
  final String model;

  const AiStatusModel({required this.status, required this.model});

  bool get isHealthy => status == 'healthy';

  factory AiStatusModel.fromJson(Map<String, dynamic> json) {
    return AiStatusModel(
      status: json[ApiKeys.aiStatusField]?.toString() ?? '',
      model: json[ApiKeys.aiModel]?.toString() ?? '',
    );
  }
}
