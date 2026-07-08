// lib/features/note/presentation/widgets/create_note_bottom_sheet.dart
//
// Matches the "Bottom Sheet Overlay" mockup: 4 note-type options + Cancel.
// Call [showCreateNoteSheet] from anywhere that already has a NoteCubit
// above it in the widget tree (e.g. NotesListScreen's FAB) — it reuses
// that same cubit instance so the list refreshes itself automatically
// after a note is created (NoteCubit.createNoteAndReturn already calls
// getNotes() internally).

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/note_cubit/note_cubit.dart';
import '../note_ui_types.dart';
import '../screens/create_canvas_note_screen.dart';
import '../screens/create_image_note_screen.dart';
import '../screens/create_text_note_screen.dart';
import '../screens/create_voice_note_screen.dart';
import '../../../../core/constants/app_strings.dart';

Future<void> showCreateNoteSheet(
  BuildContext context, {
  required int workspaceId,
  required String spaceId,
  Color accentColor = const Color(0xFF6C5CE7),
}) {
  final noteCubit = context.read<NoteCubit>();

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => BlocProvider.value(
      value: noteCubit,
      child: _CreateNoteSheet(
        workspaceId: workspaceId,
        spaceId: spaceId,
        accentColor: accentColor,
      ),
    ),
  );
}

class _CreateNoteSheet extends StatelessWidget {
  const _CreateNoteSheet({
    required this.workspaceId,
    required this.spaceId,
    required this.accentColor,
  });

  final int workspaceId;
  final String spaceId;
  final Color accentColor;

  void _openCreateScreen(BuildContext context, NoteUiType type) {
    final cubit = context.read<NoteCubit>();
    Navigator.of(context).pop(); // close the sheet first

    Widget screen = switch (type) {
      NoteUiType.text => CreateTextNoteScreen(workspaceId: workspaceId, spaceId: spaceId, accentColor: accentColor),
      NoteUiType.voice => CreateVoiceNoteScreen(workspaceId: workspaceId, spaceId: spaceId, accentColor: accentColor),
      NoteUiType.image => CreateImageNoteScreen(workspaceId: workspaceId, spaceId: spaceId, accentColor: accentColor),
      NoteUiType.canvas => CreateCanvasNoteScreen(workspaceId: workspaceId, spaceId: spaceId, accentColor: accentColor),
    };

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(value: cubit, child: screen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, -6)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: const Color(0xFFE0E0EC), borderRadius: BorderRadius.circular(4)),
            ),
            const Text(
              'Create New note',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 18),
            for (final type in NoteUiType.values) ...[
              _NoteTypeOption(type: type, onTap: () => _openCreateScreen(context, type)),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFF2F2F7),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppStrings.ntCancel, style: TextStyle(color: Color(0xFF6B6B80), fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteTypeOption extends StatelessWidget {
  const _NoteTypeOption({required this.type, required this.onTap});

  final NoteUiType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDEDF5)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: type.color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(type.icon, color: type.color, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${type.label} note',
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
                    const SizedBox(height: 2),
                    Text(type.sheetSubtitle, style: const TextStyle(fontSize: 12.5, color: Color(0xFF9A9AAE))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
