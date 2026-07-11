// lib/features/ai_chat/presentation/widgets/ai_chat_bubble.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../data/models/ai_chat_message_model.dart';

class AiChatBubble extends StatelessWidget {
  final AiChatMessageModel message;
  const AiChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == AiMessageSender.user;

    final Color bg = message.isError
        ? AppColors.error.withOpacity(0.08)
        : isUser
            ? AppColors.primary
            : AppColors.cardBackground;

    final Color fg = message.isError
        ? AppColors.error
        : isUser
            ? AppColors.white
            : AppColors.textPrimary;

    final textStyle = GoogleFonts.outfit(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: fg,
      height: 1.4,
    );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          border: !isUser && !message.isError
              ? Border.all(color: AppColors.cardBorder)
              : null,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppValues.radiusLg),
            topRight: Radius.circular(AppValues.radiusLg),
            bottomLeft: Radius.circular(isUser ? AppValues.radiusLg : 4),
            bottomRight: Radius.circular(isUser ? 4 : AppValues.radiusLg),
          ),
        ),
        child: Text(message.text, style: textStyle),
      ),
    );
  }
}
