// lib/features/note/data/data_source/note_remote_data_source.dart
//
// UPDATED — this is the fix for the gap identified earlier: the backend
// (`NoteRequest` in Contracts/note/NoteRequest.cs + NoteRequestValidator)
// fully supports Voice/Image/HandDraw content and file uploads. This file
// previously only ever sent `Title`/`Type`/`IsPinned` for anything other
// than a Text note. It now sends everything the backend contract expects:
//
//   Text     -> Text.PlainText / Text.HtmlContent / Text.RichTextJson
//   Voice    -> Voice.TranscriptText (optional) + Assets[0] = {AssetType: 'Audio', File, DurationSeconds}
//   Image    -> Image.Caption / Image.OcrText (optional) + Assets[i] = {AssetType: 'Image', File} per image
//   HandDraw -> HandDraw.DrawingJson (required) + HandDraw.ExtractedText (optional), no Assets
//
// ⚠️ SERVER-SIDE VALIDATION YOU MUST KNOW ABOUT (NoteRequestValidator.cs):
// - A Voice note is REJECTED unless `Assets` contains at least one Audio
//   file. Allowed formats are ONLY .mp3/.wav (audio/mpeg, audio/wav,
//   audio/x-wav) — NOT .m4a/.aac. Max 25MB.
// - An Image note is REJECTED unless `Assets` contains at least one Image
//   file. Allowed formats are ONLY .jpg/.jpeg/.png. Max 10MB.
// - This validation applies on UPDATE too (same `NoteRequest` contract),
//   and `NoteService.UpdateAsync` deletes the old asset file and rebuilds
//   `Assets` from whatever you send — so ANY update to a Voice/Image note
//   (including just toggling `isPinned`) must re-send a valid asset file,
//   or the request is rejected with `VoiceAssetRequired`/`ImageAssetRequired`.
//   There is no partial-update exemption. `updateNote` below has an
//   `audioFile`/`imageFiles` param for exactly this reason — see
//   note_cubit.dart's `togglePin` for how the UI currently works around it
//   (pin-toggle is only exposed for Text/HandDraw notes, which don't need a
//   re-sent file).

import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/models/filter_request.dart';
import '../../../../core/models/paginated_response.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_keys.dart';
import '../../../../core/network/api_service.dart';
import '../models/note_model.dart';

class NoteRemoteDataSource {
  final ApiService apiService;

  NoteRemoteDataSource(this.apiService);

  Future<PaginatedResponse<NoteModel>> getNotes(
      int workspaceId,
      String spaceId, {
        FilterRequest filter = const FilterRequest(),
      }) async {
    final data = await apiService.get(
      ApiEndpoints.notes(workspaceId, spaceId),
      queryParameters: filter.toQueryParams(),
    );
    return PaginatedResponse.fromJson(data, NoteModel.fromJson);
  }

  Future<NoteModel> getNoteById(
      int workspaceId,
      String spaceId,
      String noteId,
      ) async {
    final data = await apiService.get(
      ApiEndpoints.noteById(workspaceId, spaceId, noteId),
    );
    return NoteModel.fromJson(data);
  }

  /// Builds the shared multipart body for both create and update.
  /// Returns `null` fields are simply omitted (matches how FormData.fromMap
  /// already behaved for the Text-only case before).
  Future<Map<String, dynamic>> _buildFields({
    required String title,
    required String type,
    required bool isPinned,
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
  }) async {
    final fields = <String, dynamic>{
      ApiKeys.noteTitle: title,
      ApiKeys.noteType: type,
      ApiKeys.noteIsPinned: isPinned.toString(),
    };

    switch (type) {
      case 'Text':
        final effectivePlain = plainText ?? '';
        final effectiveHtml = htmlContent ?? _toHtml(effectivePlain);
        fields[ApiKeys.notePlainText] = effectivePlain;
        fields[ApiKeys.noteHtmlContent] = effectiveHtml;
        if (richTextJson != null) fields[ApiKeys.noteRichTextJson] = richTextJson;
        break;

      case 'Voice':
        if (voiceTranscriptText != null) {
          fields['Voice.TranscriptText'] = voiceTranscriptText;
        }
        if (audioFile != null) {
          fields['Assets[0].AssetType'] = 'Audio';
          fields['Assets[0].File'] = await MultipartFile.fromFile(
            audioFile.path,
            filename: audioFile.path.split(Platform.pathSeparator).last,
          );
          if (audioDurationSeconds != null) {
            fields['Assets[0].DurationSeconds'] = audioDurationSeconds.toString();
          }
        }
        break;

      case 'Image':
        if (imageCaption != null) fields['Image.Caption'] = imageCaption;
        if (imageOcrText != null) fields['Image.OcrText'] = imageOcrText;
        if (imageFiles != null) {
          for (var i = 0; i < imageFiles.length; i++) {
            fields['Assets[$i].AssetType'] = 'Image';
            fields['Assets[$i].File'] = await MultipartFile.fromFile(
              imageFiles[i].path,
              filename: imageFiles[i].path.split(Platform.pathSeparator).last,
            );
          }
        }
        break;

      case 'HandDraw':
        fields['HandDraw.DrawingJson'] = handDrawJson ?? '';
        if (handDrawExtractedText != null) {
          fields['HandDraw.ExtractedText'] = handDrawExtractedText;
        }
        break;
    }

    return fields;
  }

  Future<NoteModel> createNote({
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
    final formData = FormData.fromMap(await _buildFields(
      title: title,
      type: type,
      isPinned: isPinned,
      plainText: plainText,
      htmlContent: htmlContent,
      richTextJson: richTextJson,
      voiceTranscriptText: voiceTranscriptText,
      audioFile: audioFile,
      audioDurationSeconds: audioDurationSeconds,
      imageCaption: imageCaption,
      imageOcrText: imageOcrText,
      imageFiles: imageFiles,
      handDrawJson: handDrawJson,
      handDrawExtractedText: handDrawExtractedText,
    ));

    final data = await apiService.post(
      ApiEndpoints.notes(workspaceId, spaceId),
      data: formData,
    );
    return NoteModel.fromJson(data);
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
    final formData = FormData.fromMap(await _buildFields(
      title: title,
      type: type,
      isPinned: isPinned,
      plainText: plainText,
      htmlContent: htmlContent,
      richTextJson: richTextJson,
      voiceTranscriptText: voiceTranscriptText,
      audioFile: audioFile,
      audioDurationSeconds: audioDurationSeconds,
      imageCaption: imageCaption,
      imageOcrText: imageOcrText,
      imageFiles: imageFiles,
      handDrawJson: handDrawJson,
      handDrawExtractedText: handDrawExtractedText,
    ));

    await apiService.put(
      ApiEndpoints.noteById(workspaceId, spaceId, noteId),
      data: formData,
    );
  }

  Future<void> deleteNote(
      int workspaceId,
      String spaceId,
      String noteId,
      ) async {
    await apiService.delete(
      ApiEndpoints.noteById(workspaceId, spaceId, noteId),
    );
  }

  static String _toHtml(String text) {
    if (text.isEmpty) return '<p></p>';
    return text.split('\n').map((l) => '<p>${_esc(l)}</p>').join();
  }

  static String _esc(String t) => t
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
