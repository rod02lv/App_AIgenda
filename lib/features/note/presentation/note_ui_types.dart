// lib/features/note/presentation/note_ui_types.dart
//
// Single source of truth for how a note "type" is shown in the UI
// (icon, color, label, screen titles) vs. how it's represented on the
// backend (NoteModel.type -> 'Text' | 'Voice' | 'Image' | 'HandDraw').
//
// ⚠️ IMPORTANT NAMING MISMATCH:
// The design calls the 4th note type "Canvas" everywhere (bottom sheet,
// screen title, badge). The backend/NoteModel calls the exact same type
// "HandDraw". Nothing on the backend can be renamed, so this file is the
// ONLY place that translation happens — every screen talks in NoteUiType
// (design language) and only converts to/from the backend string right
// here, via [NoteUiTypeX.backendType] and [noteUiTypeFromBackend].

import 'package:flutter/material.dart';

/// Design-facing note type. Keep this in sync with the 4 options in the
/// "Create New note" bottom sheet.
enum NoteUiType { text, voice, image, canvas }

extension NoteUiTypeX on NoteUiType {
  /// The literal string NoteModel/NoteRemoteDataSource expects & returns.
  /// This is the only field where "canvas" turns into "HandDraw".
  String get backendType => switch (this) {
        NoteUiType.text => 'Text',
        NoteUiType.voice => 'Voice',
        NoteUiType.image => 'Image',
        NoteUiType.canvas => 'HandDraw',
      };

  /// Short badge label used on cards ("TEXT", "VOICE", "IMAGE", "CANVAS").
  String get label => switch (this) {
        NoteUiType.text => 'Text',
        NoteUiType.voice => 'Voice',
        NoteUiType.image => 'Image',
        NoteUiType.canvas => 'Canvas',
      };

  /// Title shown on the relevant "Create" screen's AppBar.
  String get createScreenTitle => switch (this) {
        NoteUiType.text => 'New Text note',
        NoteUiType.voice => 'New Voice note',
        NoteUiType.image => 'New Image note',
        NoteUiType.canvas => 'New Canvas',
      };

  /// One-line description used in the bottom sheet.
  String get sheetSubtitle => switch (this) {
        NoteUiType.text => 'Write text, ideas and documentation.',
        NoteUiType.voice => 'Record voice instantly.',
        NoteUiType.image => 'Capture or upload images.',
        NoteUiType.canvas => 'Sketch and draw freely.',
      };

  IconData get icon => switch (this) {
        NoteUiType.text => Icons.description_rounded,
        NoteUiType.voice => Icons.mic_rounded,
        NoteUiType.image => Icons.image_rounded,
        NoteUiType.canvas => Icons.brush_rounded,
      };

  /// Accent color used for badges, buttons and left-borders for this type.
  Color get color => switch (this) {
        NoteUiType.text => const Color(0xFF7B61FF),
        NoteUiType.voice => const Color(0xFF3B82F6),
        NoteUiType.image => const Color(0xFFEC4899),
        NoteUiType.canvas => const Color(0xFFF5A623),
      };
}

/// Converts the backend's `NoteModel.type` string into a [NoteUiType].
/// Defensive by design: any unrecognised/legacy value falls back to
/// [NoteUiType.text] instead of throwing, so a bad/old value from the API
/// never crashes the Notes list.
NoteUiType noteUiTypeFromBackend(String backendType) {
  switch (backendType) {
    case 'Voice':
      return NoteUiType.voice;
    case 'Image':
      return NoteUiType.image;
    case 'HandDraw':
      return NoteUiType.canvas;
    case 'Text':
    default:
      return NoteUiType.text;
  }
}

/// Relative time label used across the notes flow ("2h ago", "Yesterday"...).
/// Returns '' when [dt] is null so widgets can just do `timeAgo(x)` safely.
String timeAgo(DateTime? dt) {
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 45) return 'Just now';
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes}m ago';
  }
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatFullDate(dt);
}

const _kMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Oct 24, 2023" style absolute date, used in the note Details header.
String formatFullDate(DateTime dt) => '${_kMonths[dt.month - 1]} ${dt.day}, ${dt.year}';
