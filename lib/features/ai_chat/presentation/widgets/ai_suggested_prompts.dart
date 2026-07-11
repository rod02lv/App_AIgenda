// lib/features/ai_chat/presentation/widgets/ai_suggested_prompts.dart
//
// Static list for now — pull from a smarter source later once the
// backend's Agent Actions are wired up.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';

class AiSuggestedPrompts extends StatelessWidget {
  final ValueChanged<String> onSelect;
  const AiSuggestedPrompts({super.key, required this.onSelect});

  static const _prompts = [
    'Plan my week',
    'Summarize my notes',
    'What should I focus on today?',
    'Help me break down a task',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _prompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final prompt = _prompts[i];
          return ActionChip(
            label: Text(
              prompt,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            backgroundColor: AppColors.surface,
            side: BorderSide(color: AppColors.borderLight),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppValues.pillRadius),
            ),
            onPressed: () => onSelect(prompt),
          );
        },
      ),
    );
  }
}
