// lib/features/note/presentation/screens/create_text_note_screen.dart
//
// Matches "Create Text note" mockup. This is the ONE note type the
// provided NoteRemoteDataSource actually persists content for — title +
// plainText are sent to the API, and htmlContent is auto-generated
// server-side (data source) from plainText when you don't pass one, so
// we only ever send plainText here.
//
// Doubles as the EDIT screen: pass `existingNote` to pre-fill fields and
// call NoteCubit.updateNote instead of createNoteAndReturn.
//
// Formatting toolbar (B/I/U/checklist/bullets): the backend only accepts
// plainText/htmlContent/richTextJson as opaque strings — there's no rich
// text editor package wired into the logic files you shared, so these
// buttons apply lightweight markdown-style tokens directly into the plain
// text (e.g. wrapping the selection in **bold**). It's a real, working
// feature, just not a WYSIWYG renderer. Swap `_wrapSelection` for a real
// rich text editor's API if/when you add one.
//
// "AI Assist": no AI endpoint exists in the provided logic files for
// notes, so this button is wired to a clear placeholder instead of a
// silent no-op.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/note_model.dart';
import '../../logic/note_cubit/note_cubit.dart';
import '../note_ui_types.dart';
import '../../../../core/constants/app_strings.dart';

class CreateTextNoteScreen extends StatefulWidget {
  const CreateTextNoteScreen({
    super.key,
    required this.workspaceId,
    required this.spaceId,
    this.existingNote,
    this.accentColor = const Color(0xFF6C5CE7),
  });

  final int workspaceId;
  final String spaceId;

  /// Pass the note being edited to switch this screen into edit mode.
  final NoteModel? existingNote;

  /// The space's real accent color (see SpaceColorService) — defaults to
  /// this package's original hardcoded chrome purple so the screen still
  /// works standalone if no color is passed in.
  final Color accentColor;

  bool get isEditing => existingNote != null;

  @override
  State<CreateTextNoteScreen> createState() => _CreateTextNoteScreenState();
}

class _CreateTextNoteScreenState extends State<CreateTextNoteScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingNote?.title ?? '');
    _contentController = TextEditingController(text: widget.existingNote?.plainText ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _wrapSelection(String marker) {
    final sel = _contentController.selection;
    final text = _contentController.text;
    if (!sel.isValid || sel.isCollapsed) {
      // No selection: insert an empty marker pair at the cursor.
      final pos = sel.baseOffset >= 0 ? sel.baseOffset : text.length;
      final newText = text.replaceRange(pos, pos, '$marker$marker');
      _contentController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: pos + marker.length),
      );
      return;
    }
    final selected = text.substring(sel.start, sel.end);
    final replaced = '$marker$selected$marker';
    final newText = text.replaceRange(sel.start, sel.end, replaced);
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: sel.start + replaced.length),
    );
  }

  void _insertLinePrefix(String prefix) {
    final sel = _contentController.selection;
    final text = _contentController.text;
    final cursor = sel.baseOffset >= 0 ? sel.baseOffset : text.length;
    final lineStart = text.lastIndexOf('\n', (cursor - 1).clamp(0, text.length)) + 1;
    final newText = text.replaceRange(lineStart, lineStart, prefix);
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor + prefix.length),
    );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.ntGiveNoteTitleFirst)),
      );
      return;
    }

    setState(() => _saving = true);
    final cubit = context.read<NoteCubit>();
    try {
      if (widget.isEditing) {
        await cubit.updateNote(
          workspaceId: widget.workspaceId,
          spaceId: widget.spaceId,
          noteId: widget.existingNote!.id,
          title: title,
          type: NoteUiType.text.backendType,
          isPinned: widget.existingNote!.isPinned,
          plainText: _contentController.text,
        );
      } else {
        await cubit.createNoteAndReturn(
          workspaceId: widget.workspaceId,
          spaceId: widget.spaceId,
          title: title,
          type: NoteUiType.text.backendType,
          plainText: _contentController.text,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppStrings.ntCouldNotSaveNote}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F0FB),
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: widget.accentColor.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(Icons.arrow_back, size: 18, color: widget.accentColor),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.isEditing ? 'Edit Text note' : NoteUiType.text.createScreenTitle,
          style: const TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                        decoration: const InputDecoration(
                          hintText: 'note Title',
                          hintStyle: TextStyle(color: Color(0xFFD4D4E3), fontWeight: FontWeight.w700, fontSize: 26),
                          border: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 13, color: Color(0xFFB0B0C3)),
                          const SizedBox(width: 6),
                          Text(
                            widget.isEditing
                                ? 'Created ${formatFullDate(widget.existingNote!.createdAt ?? now)}'
                                : 'Today, ${formatFullDate(now)}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFFB0B0C3), fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 10),
                          const Text('•', style: TextStyle(color: Color(0xFFB0B0C3))),
                          const SizedBox(width: 10),
                          const Icon(Icons.access_time, size: 13, color: Color(0xFFB0B0C3)),
                          const SizedBox(width: 6),
                          Text(
                            widget.isEditing ? 'Editing now' : 'Just now',
                            style: const TextStyle(fontSize: 12, color: Color(0xFFB0B0C3), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _contentController,
                        minLines: 8,
                        maxLines: null,
                        style: const TextStyle(fontSize: 15.5, height: 1.5, color: Color(0xFF3A3A4E)),
                        decoration: const InputDecoration(
                          hintText: 'Start typing your brilliance…',
                          hintStyle: TextStyle(color: Color(0xFFC8C8DC)),
                          border: InputBorder.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildToolbar(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.done_all_rounded),
                  label: Text(_saving ? AppStrings.ntSavingEllipsis : AppStrings.ntSaveNote, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFEAE6F7), borderRadius: BorderRadius.circular(20)),
      // Allow the toolbar to scroll horizontally on narrow screens to avoid
      // RenderFlex overflow. Keep icon sizing small and make the AI button
      // shrinkable.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.format_bold, size: 20),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              onPressed: () => _wrapSelection('**'),
            ),
            IconButton(
              icon: const Icon(Icons.format_italic, size: 20),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              onPressed: () => _wrapSelection('_'),
            ),
            IconButton(
              icon: const Icon(Icons.format_underline, size: 20),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              onPressed: () => _wrapSelection('__'),
            ),
            IconButton(
              icon: const Icon(Icons.checklist_rounded, size: 20),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              onPressed: () => _insertLinePrefix('[ ] '),
            ),
            IconButton(
              icon: const Icon(Icons.format_list_bulleted, size: 20),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              onPressed: () => _insertLinePrefix('- '),
            ),
            IconButton(
              icon: const Icon(Icons.attach_file, size: 20),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.ntAttachmentsNeedBackend)),
              ),
            ),
            const SizedBox(width: 8),
            // Make AI Assist button shrink when needed
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 0),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.ntAIAssistNeedsEndpoint)),
                ),
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: Text(AppStrings.ntAIAssistLabel, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
