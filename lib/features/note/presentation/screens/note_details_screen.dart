// lib/features/note/presentation/screens/note_details_screen.dart
//
// Matches "note Details (Multi-Format)" mockup, adapted to what NoteModel
// actually returns:
//   - Created/Edited timestamps: real (createdAt/updatedAt) ✅
//   - Creator name + avatar: DROPPED — NoteModel has no author field at
//     all. Faking a name/avatar here would be actively misleading, so the
//     creator card was replaced with a plain timestamp strip.
//   - Text notes: full content shown (plainText) ✅
//   - Voice notes: UPDATED — `NoteModel.audioAsset` (see note_model.dart)
//     now carries a real `storageUrl` from the backend's Assets array, so
//     this plays the actual uploaded recording via `audioplayers`.
//     Transcript is still shown underneath when present.
//   - Image notes: UPDATED — `NoteModel.imageAssets` now renders the real
//     uploaded image(s) via `Image.network`.
//   - Canvas notes: `handDrawJson` comes back from the API. If it was
//     produced by this app's own CanvasDocument format (see
//     canvas_painter.dart) it's rendered read-only; anything else falls
//     back to `handDrawExtractedText` or a placeholder.
//
// Set `kApiHost` below to your real API host before Voice/Image playback
// will actually resolve (see its TODO comment).
//
// Actions: Edit (text notes reopen CreateTextNoteScreen in edit mode —
// other types have no editable content yet, see the respective create
// screens), Share (left as a hook, no share target was in scope), AI
// Summarize (no AI endpoint in the provided logic files — wired to a
// clear placeholder instead of a silent no-op), Delete.

import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/note_model.dart';
import '../../logic/note_cubit/note_cubit.dart';
import '../../logic/note_cubit/note_state.dart';
import '../note_ui_types.dart';
import '../widgets/canvas_painter.dart';
import 'create_text_note_screen.dart';
import '../../../../core/constants/app_strings.dart';

// ⚠️ TODO: point this at your API's HOST (scheme + domain), NOT the "/api"
// base path — `NoteAsset.storageUrl` is a path relative to the host
// (e.g. "/uploads/notes/voice/xxx.wav"), served as a static file, not
// through the "/api/..." routes. Wire this to whatever constant your
// `ApiEndpoints`/`ApiService` already uses for the host (e.g.
// `ApiEndpoints.baseUrl` with any trailing "/api" stripped off).
const String kApiHost = 'https://TODO-your-api-host.example.com';

class NoteDetailsScreen extends StatefulWidget {
  const NoteDetailsScreen({
    super.key,
    required this.workspaceId,
    required this.spaceId,
    required this.initialNote,
    this.accentColor = const Color(0xFF6C5CE7),
  });

  final int workspaceId;
  final String spaceId;
  final NoteModel initialNote;

  /// The space's real accent color — defaults to this package's original
  /// hardcoded chrome purple so the screen still works standalone.
  final Color accentColor;

  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  late NoteModel _note;

  @override
  void initState() {
    super.initState();
    _note = widget.initialNote;
    // Refresh from the server in case the note changed since the list
    // was loaded (e.g. edited on another device).
    context.read<NoteCubit>().getNoteById(widget.workspaceId, widget.spaceId, _note.id);
  }

  Future<void> _editTextNote() async {
    final cubit = context.read<NoteCubit>();
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: CreateTextNoteScreen(
            workspaceId: widget.workspaceId,
            spaceId: widget.spaceId,
            existingNote: _note,
            accentColor: widget.accentColor,
          ),
        ),
      ),
    );
    if (result == true && mounted) {
      cubit.getNoteById(widget.workspaceId, widget.spaceId, _note.id);
    }
  }

  Future<void> _confirmDelete() async {
    final cubit = context.read<NoteCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.ntDeleteNoteTitle),
        content: Text(AppStrings.ntThisCantBeUndone),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(AppStrings.ntCancel)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.ntDelete, style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteNote(widget.workspaceId, widget.spaceId, _note.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NoteCubit, NoteState>(
      listener: (context, state) {
        if (state is NoteDetailSuccess && state.note.id == _note.id) {
          setState(() => _note = state.note);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FC),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F8FC),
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
            _note.title.isNotEmpty ? _note.title : 'Untitled note',
            style: const TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              _buildTimestampCard(),
              const SizedBox(height: 18),
              _buildContentForType(),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(context),
      ),
    );
  }

  Widget _buildTimestampCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: noteUiTypeFromBackend(_note.type).color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(noteUiTypeFromBackend(_note.type).icon, color: noteUiTypeFromBackend(_note.type).color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(noteUiTypeFromBackend(_note.type).label, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _note.createdAt != null ? 'Created ${formatFullDate(_note.createdAt!)}' : '',
                style: const TextStyle(fontSize: 12, color: Color(0xFF9A9AAE), fontWeight: FontWeight.w600),
              ),
              if (_note.updatedAt != null) ...[
                const SizedBox(height: 2),
                Text(
                  'Edited ${timeAgo(_note.updatedAt)}',
                  style: TextStyle(fontSize: 12, color: widget.accentColor, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContentForType() {
    switch (noteUiTypeFromBackend(_note.type)) {
      case NoteUiType.text:
        return _TextContent(note: _note);
      case NoteUiType.voice:
        return _VoiceContent(note: _note);
      case NoteUiType.image:
        return _ImageContent(note: _note);
      case NoteUiType.canvas:
        return _CanvasContent(note: _note);
    }
  }

  Widget _buildBottomBar(BuildContext context) {
    final isText = noteUiTypeFromBackend(_note.type) == NoteUiType.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(color: Colors.white),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Color(0xFF6B6B80)),
              onPressed: isText
                  ? _editTextNote
                  : () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(AppStrings.ntEditingNotesNotSupported.replaceFirst('%s', noteUiTypeFromBackend(_note.type).label.toLowerCase()))),
                      ),
            ),
            IconButton(
              icon: const Icon(Icons.ios_share_outlined, color: Color(0xFF6B6B80)),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.ntSharingNeedsTarget)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: ElevatedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.ntAISummarizeNeedsEndpoint)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: Text(AppStrings.ntAISummarizeLabel, style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _confirmDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _TextContent extends StatelessWidget {
  const _TextContent({required this.note});
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Text(
        note.plainText?.isNotEmpty == true ? note.plainText! : 'This note has no content yet.',
        style: const TextStyle(fontSize: 15.5, height: 1.6, color: Color(0xFF3A3A4E)),
      ),
    );
  }
}

class _VoiceContent extends StatefulWidget {
  const _VoiceContent({required this.note});
  final NoteModel note;

  @override
  State<_VoiceContent> createState() => _VoiceContentState();
}

class _VoiceContentState extends State<_VoiceContent> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _isPlaying = s == PlayerState.playing);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(String url) async {
    if (_isPlaying) {
      await _player.pause();
    } else if (_position > Duration.zero && _position < _duration) {
      await _player.resume();
    } else {
      await _player.play(UrlSource(url));
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final color = NoteUiType.voice.color;
    final asset = widget.note.audioAsset;
    final url = asset?.resolveUrl(kApiHost);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (url != null)
            Row(
              children: [
                InkWell(
                  onTap: () => _togglePlay(url),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow_rounded, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(asset!.fileName, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: _duration.inMilliseconds == 0 ? 0 : _position.inMilliseconds / _duration.inMilliseconds,
                        color: color,
                        backgroundColor: color.withOpacity(0.15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(_fmt(_duration.inMilliseconds > 0 ? _duration : Duration(seconds: asset.durationSeconds ?? 0)),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9A9AAE), fontWeight: FontWeight.w600)),
              ],
            )
          else
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                  child: Icon(Icons.graphic_eq_rounded, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(AppStrings.ntNoAudio, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF9A9AAE))),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Text(
            widget.note.voiceTranscriptText?.isNotEmpty == true
                ? widget.note.voiceTranscriptText!
                : 'No transcript available yet for this recording.',
            style: const TextStyle(fontSize: 14.5, height: 1.5, color: Color(0xFF6B6B80)),
          ),
        ],
      ),
    );
  }
}

class _ImageContent extends StatelessWidget {
  const _ImageContent({required this.note});
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    final color = NoteUiType.image.color;
    final images = note.imageAssets;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (images.isNotEmpty)
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    images[i].resolveUrl(kApiHost),
                    width: 160,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      width: 160,
                      height: 160,
                      color: color.withOpacity(0.08),
                      alignment: Alignment.center,
                      child: Icon(Icons.broken_image_outlined, color: color),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              height: 140,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.image_outlined, color: color, size: 40),
            ),
          const SizedBox(height: 14),
          if (note.imageCaption?.isNotEmpty == true) ...[
            Text(AppStrings.ntCaption, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 4),
            Text(note.imageCaption!, style: const TextStyle(fontSize: 14, color: Color(0xFF6B6B80))),
            const SizedBox(height: 12),
          ],
          if (note.imageOcrText?.isNotEmpty == true) ...[
            Text(AppStrings.ntDetectedText, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 4),
            Text(note.imageOcrText!, style: const TextStyle(fontSize: 14, color: Color(0xFF6B6B80))),
          ],
        ],
      ),
    );
  }
}

class _CanvasContent extends StatelessWidget {
  const _CanvasContent({required this.note});
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    final color = NoteUiType.canvas.color;
    CanvasDocument? doc;
    if (note.handDrawJson?.isNotEmpty == true) {
      try {
        doc = CanvasDocument.fromJson(jsonDecode(note.handDrawJson!) as Map<String, dynamic>);
      } catch (_) {
        doc = null; // not in this app's own format — fall back below.
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (doc != null && doc.elements.isNotEmpty)
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFFF7F8FC), borderRadius: BorderRadius.circular(16)),
                child: CustomPaint(painter: CanvasPainter(elements: doc.elements)),
              ),
            )
          else
            Container(
              width: double.infinity,
              height: 160,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.brush_outlined, color: color, size: 40),
            ),
          if (note.handDrawExtractedText?.isNotEmpty == true) ...[
            const SizedBox(height: 14),
            Text(AppStrings.ntExtractedText, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 4),
            Text(note.handDrawExtractedText!, style: const TextStyle(fontSize: 14, color: Color(0xFF6B6B80))),
          ],
        ],
      ),
    );
  }
}
