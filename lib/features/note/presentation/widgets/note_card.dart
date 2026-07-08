// lib/features/note/presentation/widgets/note_card.dart
//
// Card used inside the Notes List screen.
//
// Design note (read before "fixing" this to match the mockup 1:1):
// The "Notes List (Semantic System)" mockup shows a real audio waveform
// with a duration ("04:12") on Voice cards, a real thumbnail on Image
// cards, and a creator avatar + name on every card.
//
// NoteModel does not carry any of that:
//   - no audio URL / duration for Voice notes (only `voiceTranscriptText`)
//   - no image URL for Image notes (only `imageCaption` / `imageOcrText`)
//   - no author/creator field at all
//
// Rather than fabricating fake durations, thumbnails or names, this card:
//   - shows a colored type-icon tile instead of a fake waveform/thumbnail
//   - shows the real preview text (NoteModel.previewText)
//   - shows the real relative time (createdAt/updatedAt)
//   - drops the creator row entirely
//
// If the backend adds `authorName`/`authorAvatarUrl`, `audioUrl`+`durationMs`,
// or `imageUrl`, wire them in at the marked TODOs and the richer visuals
// (waveform / thumbnail / avatar) can come back.

import 'package:flutter/material.dart';

import '../../data/models/note_model.dart';
import '../note_ui_types.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
  });

  final NoteModel note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final uiType = noteUiTypeFromBackend(note.type);
    return uiType == NoteUiType.text
        ? _TextNoteCard(note: note, uiType: uiType, onTap: onTap, onLongPress: onLongPress)
        : _MediaNoteCard(note: note, uiType: uiType, onTap: onTap, onLongPress: onLongPress);
  }
}

/// Matches the "Text" card in the mockup: colored left border, small
/// uppercase badge, title, 2-line preview, pin dot.
class _TextNoteCard extends StatelessWidget {
  const _TextNoteCard({
    required this.note,
    required this.uiType,
    required this.onTap,
    required this.onLongPress,
  });

  final NoteModel note;
  final NoteUiType uiType;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      onTap: onTap,
      onLongPress: onLongPress,
      leftBorderColor: uiType.color,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(uiType.icon, size: 14, color: uiType.color),
                const SizedBox(width: 6),
                Text(
                  uiType.label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: uiType.color,
                  ),
                ),
                const Spacer(),
                if (note.isPinned)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: uiType.color, shape: BoxShape.circle),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              note.title.isNotEmpty ? note.title : 'Untitled note',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (note.previewText.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                note.previewText,
                style: const TextStyle(fontSize: 13.5, height: 1.35, color: Color(0xFF8E8EA8)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 10),
            Text(
              timeAgo(note.updatedAt ?? note.createdAt),
              style: const TextStyle(fontSize: 12, color: Color(0xFFB0B0C3)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared layout for Voice / Image / Canvas cards — icon tile instead of
/// a fake waveform/thumbnail (see file header for why).
class _MediaNoteCard extends StatelessWidget {
  const _MediaNoteCard({
    required this.note,
    required this.uiType,
    required this.onTap,
    required this.onLongPress,
  });

  final NoteModel note;
  final NoteUiType uiType;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      onTap: onTap,
      onLongPress: onLongPress,
      leftBorderColor: uiType.color,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: uiType.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(uiType.icon, color: uiType.color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        uiType.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: uiType.color,
                        ),
                      ),
                      const Spacer(),
                      if (note.isPinned)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: uiType.color, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note.title.isNotEmpty ? note.title : uiType.createScreenTitle,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (note.previewText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.previewText,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF8E8EA8)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    timeAgo(note.updatedAt ?? note.createdAt),
                    style: const TextStyle(fontSize: 12, color: Color(0xFFB0B0C3)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.child,
    required this.onTap,
    required this.leftBorderColor,
    this.onLongPress,
  });

  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color leftBorderColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: leftBorderColor, width: 4)),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
