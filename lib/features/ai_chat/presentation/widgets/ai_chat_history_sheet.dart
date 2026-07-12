import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_values.dart';
import '../../data/models/ai_chat_session_model.dart';

class AiChatHistorySheet extends StatelessWidget {
  final List<AiChatSessionModel> sessions;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDelete;

  const AiChatHistorySheet({
    super.key,
    required this.sessions,
    required this.onSelect,
    required this.onDelete,
  });

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return AppStrings.aiJustNow;
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppValues.paddingLg),
              child: Text(
                AppStrings.aiChatHistoryTitle,
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ),
            if (sessions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  AppStrings.aiNoPastChats,
                  style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: sessions.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.borderLight),
                  itemBuilder: (context, i) {
                    final s = sessions[i];
                    return ListTile(
                      title: Text(
                        s.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textPrimary),
                      ),
                      subtitle: Text(
                        _formatDate(s.updatedAt),
                        style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.textSecondary),
                        onPressed: () => onDelete(s.id),
                      ),
                      onTap: () => onSelect(s.id),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
