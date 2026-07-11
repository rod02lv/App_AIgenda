// lib/features/ai_chat/presentation/screens/ai_chat_screen.dart
//
// Wire this into your router with:
//   BlocProvider(create: (_) => getIt<AiChatCubit>(), child: const AiChatScreen())
// (already wired for you in ROUTER_SNIPPET_TO_ADD.dart)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../logic/ai_chat_cubit/ai_chat_cubit.dart';
import '../../logic/ai_chat_cubit/ai_chat_state.dart';
import '../widgets/ai_chat_bubble.dart';
import '../widgets/ai_suggested_prompts.dart';
import '../widgets/ai_welcome_card.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    context.read<AiChatCubit>().loadWelcome();
  }

  Future<void> _loadUserName() async {
    final firstName = await SecureStorageService().getFirstName();
    setState(() {
      _userName = firstName;
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          AppStrings.aiAssistant,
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
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.aiLoadingWelcome,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (state is AiChatWelcomeFailed) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppValues.paddingXl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.error_outline, color: AppColors.error, size: 32),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppValues.radiusLg),
                            ),
                          ),
                          onPressed: () =>
                              context.read<AiChatCubit>().startEmptyConversation(),
                          child: Text(
                            AppStrings.aiStartChatting,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                              fontSize: 14,
                            ),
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
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    itemCount: ready.messages.length + (ready.isSending ? 1 : 0) + (ready.messages.isEmpty ? 1 : 0),
                    itemBuilder: (context, i) {
                      // Welcome card at the top if no messages
                      if (ready.messages.isEmpty && i == 0) {
                        return AiWelcomeCard(
                          welcomeMessage: ready.welcomeMessage,
                          userName: _userName,
                        );
                      }
                      
                      // Adjust index for messages after welcome card
                      final msgIndex = ready.messages.isEmpty ? i - 1 : i;
                      
                      if (msgIndex >= ready.messages.length) {
                        // "AI is typing" placeholder while isSending is true
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Center(
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      return AiChatBubble(message: ready.messages[msgIndex]);
                    },
                  ),
                ),
                if (ready.messages.length <= 2) ...[
                  AiSuggestedPrompts(onSelect: _send),
                  const SizedBox(height: 8),
                ],
                _InputBar(
                  controller: _controller,
                  enabled: !ready.isSending,
                  onSend: _send,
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

  const _InputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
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
                hintText: AppStrings.aiAskPlaceholder,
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
