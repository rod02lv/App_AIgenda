// lib/features/note/data/repositories/note_repository_impl.dart
//
// UPDATED — threads the new Voice/Image/HandDraw params through to
// NoteRemoteDataSource. Also update `NoteRepository` (the abstract class in
// domain/note_repository.dart) with the same new optional params on
// `createNote`/`updateNote`, or Dart will complain about the `@override`
// signature no longer matching.

import 'dart:io';

import '../../../../core/models/filter_request.dart';
import '../../../../core/models/paginated_response.dart';
import '../../domain/note_repository.dart';
import '../data_source/note_remote_data_source.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteRemoteDataSource remote;

  NoteRepositoryImpl(this.remote);

  @override
  Future<PaginatedResponse<NoteModel>> getNotes(
      int workspaceId,
      String spaceId, {
        FilterRequest filter = const FilterRequest(),
      }) => remote.getNotes(workspaceId, spaceId, filter: filter);

  @override
  Future<NoteModel> getNoteById(
      int workspaceId,
      String spaceId,
      String noteId,
      ) => remote.getNoteById(workspaceId, spaceId, noteId);

  @override
  Future<NoteModel> createNote({
    required int workspaceId,
    required String spaceId,
    required String title,
    String type = 'Text',
    bool isPinned = false,
    String? plainText,
    String? htmlContent,
    String? richTextJson,
    String? voiceTranscriptText,
    File? audioFile,
    int? audioDurationSeconds,
    String? imageCaption,
    String? imageOcrText,
    List<File>? imageFiles,
    String? handDrawJson,
    String? handDrawExtractedText,
  }) => remote.createNote(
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

  @override
  Future<void> updateNote({
    required int workspaceId,
    required String spaceId,
    required String noteId,
    required String title,
    String type = 'Text',
    bool isPinned = false,
    String? plainText,
    String? htmlContent,
    String? richTextJson,
    String? voiceTranscriptText,
    File? audioFile,
    int? audioDurationSeconds,
    String? imageCaption,
    String? imageOcrText,
    List<File>? imageFiles,
    String? handDrawJson,
    String? handDrawExtractedText,
  }) => remote.updateNote(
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

  @override
  Future<void> deleteNote(
      int workspaceId,
      String spaceId,
      String noteId,
      ) => remote.deleteNote(workspaceId, spaceId, noteId);
}
