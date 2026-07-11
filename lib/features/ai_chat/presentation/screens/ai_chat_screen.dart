// lib/features/ai_chat/presentation/screens/ai_chat_screen.dart
//
// Wire this into your router with:
//   BlocProvider(create: (_) => getIt<AiChatCubit>(), child: const AiChatScreen())
// (already wired for you in ROUTER_SNIPPET_TO_ADD.dart)
//
// ⚠️ NEW DEPENDENCY: the PDF attach button uses the `file_picker`
// package. Add `file_picker: ^8.0.0` (or newer) to pubspec.yaml if it's
// not already there, then `flutter pub get`.
//
// Sending still uses the non-streaming sendMessage() — kept as-is since
// it's the one confirmed to at least reach the backend successfully.
// Swap the call in _send() to sendMessageStreaming() once you've
// verified /api/ai/chat/stream works against the live backend; the
// Cubit/UI both already support it (see AiChatBubble/_InputBar below).

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../logic/ai_chat_cubit/ai_chat_cubit.dart';
import '../../logic/ai_chat_cubit/ai_chat_state.dart';
import '../widgets/ai_chat_bubble.dart';
import '../widgets/ai_suggested_prompts.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<AiChatCubit>().loadWelcome();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send([String? presetText]) {
    final text = presetText ?? _controller.text;
    if (text.trim().isEmpty) return;
    context.read<AiChatCubit>().sendMessage(text);
    _controller.clear();
    _scrollToBottom();
  }

  Future<void> _attachPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final path = result?.files.single.path;
    if (path == null) return; // user cancelled the picker

    await context.read<AiChatCubit>().attachAndParsePdf(File(path));
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          'AI Assistant',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: BlocConsumer<AiChatCubit, AiChatState>(
          listener: (context, state) {
            if (state is AiChatReady) _scrollToBottom();
          },
          builder: (context, state) {
            if (state is AiChatWelcomeLoading || state is AiChatInitial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state is AiChatWelcomeFailed) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppValues.paddingXl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            context.read<AiChatCubit>().startEmptyConversation(),
                        child: Text(
                          'Start chatting anyway',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final ready = state as AiChatReady;

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: ready.messages.length + (ready.isSending ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i >= ready.messages.length) {
                        // "AI is typing" placeholder while isSending is true
                        return const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        );
                      }
                      return AiChatBubble(message: ready.messages[i]);
                    },
                  ),
                ),
                if (ready.messages.length <= 1) ...[
                  AiSuggestedPrompts(onSelect: _send),
                  const SizedBox(height: 8),
                ],
                _InputBar(
                  controller: _controller,
                  enabled: !ready.isSending,
                  onSend: _send,
                  onAttachPdf: _attachPdf,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String?> onSend;
  final VoidCallback onAttachPdf;

  const _InputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.onAttachPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: enabled ? onAttachPdf : null,
            icon: const Icon(Icons.attach_file, color: AppColors.textSecondary),
            tooltip: 'Attach a PDF',
          ),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(null),
              style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Ask AIgenda anything...',
                hintStyle: GoogleFonts.outfit(
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppValues.pillRadius),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppValues.pillRadius),
                  borderSide: BorderSide(color: AppColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppValues.pillRadius),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: enabled ? AppColors.primary : AppColors.grey,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: enabled ? () => onSend(null) : null,
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.arrow_upward, color: AppColors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
