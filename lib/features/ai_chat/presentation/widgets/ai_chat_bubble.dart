// lib/features/ai_chat/presentation/widgets/ai_chat_bubble.dart

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/models/ai_chat_message_model.dart';

class AiChatBubble extends StatelessWidget {
  final AiChatMessageModel message;
  const AiChatBubble({super.key, required this.message});

  Future<String> _replaceUserIdWithName(String text) async {
    try {
      final secureStorage = SecureStorageService();
      final firstName = await secureStorage.getFirstName();
      
      final patterns = [
        RegExp(r'user[_\s-]?id[:=\s]*([0-9a-zA-Z\-]+)', caseSensitive: false),
        RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', caseSensitive: false),
        RegExp(r'\b\d{4,}\b'),
      ];

      String result = text;
      for (final pattern in patterns) {
        if (pattern.hasMatch(result)) {
          result = result.replaceAll(pattern, firstName?.isNotEmpty == true ? firstName! : 'Ro');
          break;
        }
      }
      return result;
    } catch (e) {
      return text;
    }
  }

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.attachedFileName != null) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.picture_as_pdf, size: 14, color: fg.withOpacity(0.85)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      message.attachedFileName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(fontSize: 12, color: fg.withOpacity(0.85)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            if (isUser)
              Text(message.text, style: textStyle)
            else
              FutureBuilder<String>(
                future: _replaceUserIdWithName(message.text),
                builder: (context, snapshot) {
                  final displayText = snapshot.data ?? message.text;
                  return MarkdownBody(
                    data: displayText,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(
                      Theme.of(context).copyWith(
                        textTheme: Theme.of(context).textTheme.apply(
                          bodyColor: fg,
                          displayColor: fg,
                        ),
                      ),
                    ).copyWith(
                      a: GoogleFonts.outfit(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                        fontSize: 15,
                      ),
                      p: textStyle,
                      h1: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: fg,
                        height: 1.4,
                      ),
                      h2: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: fg,
                        height: 1.4,
                      ),
                      h3: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: fg,
                        height: 1.4,
                      ),
                      code: GoogleFonts.outfit(
                        fontSize: 13,
                        color: fg,
                        backgroundColor: fg.withOpacity(0.08),
                      ),
                      blockquote: GoogleFonts.outfit(
                        fontSize: 15,
                        color: fg.withOpacity(0.8),
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                    onTapLink: (text, href, title) {
                      if (href != null) {
                        launchUrl(Uri.parse(href));
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
