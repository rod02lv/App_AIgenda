// lib/features/note/logic/note_cubit/note_cubit.dart
//
// UPDATED — createNoteAndReturn/updateNote now accept the Voice/Image/
// HandDraw params `note_remote_data_source.dart` needs. `togglePin` now
// guards against Voice/Image notes: the backend re-validates and rebuilds
// `Assets` on every update (see note_remote_data_source.dart header), so a
// pin toggle without re-sending the original file would be rejected by the
// API with `VoiceAssetRequired`/`ImageAssetRequired`. Rather than fail
// silently, this throws a clear error the UI can show — Text and HandDraw
// notes don't need a file, so pin-toggle still works for those exactly as
// before.

import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/filter_request.dart';
import '../../domain/note_repository.dart';
import '../../data/models/note_model.dart';
import 'note_state.dart';

class NoteCubit extends Cubit<NoteState> {
  final NoteRepository repository;

  NoteCubit(this.repository) : super(NoteInitial());

  Future<void> getNotes(
      int workspaceId,
      String spaceId, {
        FilterRequest filter = const FilterRequest(),
      }) async {
    try {
      emit(NoteLoading());
      final result = await repository.getNotes(workspaceId, spaceId, filter: filter);
      emit(NotesSuccess(result));
    } catch (e) {
      emit(NoteError(_handleError(e)));
    }
  }

  Future<void> getNoteById(
      int workspaceId,
      String spaceId,
      String noteId,
      ) async {
    try {
      emit(NoteLoading());
      final note = await repository.getNoteById(workspaceId, spaceId, noteId);
      emit(NoteDetailSuccess(note));
    } catch (e) {
      emit(NoteError(_handleError(e)));
    }
  }

  Future<NoteModel> createNoteAndReturn({
    required int workspaceId,
    required String spaceId,
    required String title,
    String type = 'Text',
    bool isPinned = false,
    // Text
    String? plainText,
    String? htmlContent,
    String? richTextJson,
    // Voice
    String? voiceTranscriptText,
    File? audioFile,
    int? audioDurationSeconds,
    // Image
    String? imageCaption,
    String? imageOcrText,
    List<File>? imageFiles,
    // HandDraw
    String? handDrawJson,
    String? handDrawExtractedText,
  }) async {
    try {
      final note = await repository.createNote(
        workspaceId:  workspaceId,
        spaceId:      spaceId,
        title:        title,
        type:         type,
        isPinned:     isPinned,
        plainText:    plainText,
        htmlContent:  htmlContent,
        richTextJson: richTextJson,
        voiceTranscriptText: voiceTranscriptText,
        audioFile: audioFile,
        audioDurationSeconds: audioDurationSeconds,
        imageCaption: imageCaption,
        imageOcrText: imageOcrText,
        imageFiles: imageFiles,
        handDrawJson: handDrawJson,
        handDrawExtractedText: handDrawExtractedText,
      );
      await getNotes(workspaceId, spaceId);
      return note;
    } catch (e) {
      emit(NoteError(_handleError(e)));
      rethrow;
    }
  }

  Future<void> updateNote({
    required int workspaceId,
    required String spaceId,
    required String noteId,
    required String title,
    String type = 'Text',
    bool isPinned = false,
    // Text
    String? plainText,
    String? htmlContent,
    String? richTextJson,
    // Voice
    String? voiceTranscriptText,
    File? audioFile,
    int? audioDurationSeconds,
    // Image
    String? imageCaption,
    String? imageOcrText,
    List<File>? imageFiles,
    // HandDraw
    String? handDrawJson,
    String? handDrawExtractedText,
  }) async {
    try {
      emit(NoteLoading());
      await repository.updateNote(
        workspaceId:  workspaceId,
        spaceId:      spaceId,
        noteId:       noteId,
        title:        title,
        type:         type,
        isPinned:     isPinned,
        plainText:    plainText,
        htmlContent:  htmlContent,
        richTextJson: richTextJson,
        voiceTranscriptText: voiceTranscriptText,
        audioFile: audioFile,
        audioDurationSeconds: audioDurationSeconds,
        imageCaption: imageCaption,
        imageOcrText: imageOcrText,
        imageFiles: imageFiles,
        handDrawJson: handDrawJson,
        handDrawExtractedText: handDrawExtractedText,
      );
      await getNotes(workspaceId, spaceId);
    } catch (e) {
      emit(NoteError(_handleError(e)));
    }
  }

  Future<void> deleteNote(
      int workspaceId,
      String spaceId,
      String noteId,
      ) async {
    try {
      emit(NoteLoading());
      await repository.deleteNote(workspaceId, spaceId, noteId);
      await getNotes(workspaceId, spaceId);
    } catch (e) {
      emit(NoteError(_handleError(e)));
    }
  }

  /// Only safe for Text/HandDraw notes — see file header. Voice/Image
  /// notes need `updateNote(... audioFile:/imageFiles:)` with the file
  /// re-attached instead; the UI hides the pin option for those types.
  Future<void> togglePin({
    required int workspaceId,
    required String spaceId,
    required NoteModel note,
  }) async {
    if (note.type == 'Voice' || note.type == 'Image') {
      emit(NoteError(
        'Pinning a ${note.type} note needs its file re-attached (backend '
        'requires a fresh asset on every update) — not supported from this '
        'quick action yet.',
      ));
      return;
    }

    await updateNote(
      workspaceId: workspaceId,
      spaceId:     spaceId,
      noteId:      note.id,
      title:       note.title,
      type:        note.type,
      isPinned:    !note.isPinned,
      plainText:   note.plainText,
      htmlContent: note.text?.htmlContent,
      handDrawJson: note.handDrawJson,
      handDrawExtractedText: note.handDrawExtractedText,
    );
  }

  String _handleError(dynamic error) => error.toString();
}
