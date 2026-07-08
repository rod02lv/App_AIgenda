// lib/features/note/data/models/note_model.dart
//
// UPDATED — added `NoteAsset` + `NoteModel.assets`.
//
// Confirmed against the real backend (NoteResponse / NoteAssetItemResponse
// in NoteService.cs): every note carries an `assets` array, and each asset
// has a real `storageUrl` (e.g. "/uploads/notes/voice/<guid>.wav" or
// "/uploads/notes/images/<guid>.jpg"). The previous version of this file
// never parsed that array, which is why Voice/Image notes looked like they
// had no playable audio / no image — the data was always there, it just
// wasn't being read.
//
// `storageUrl` is a path relative to your API host, not a full URL — combine
// it with your API's base host (NOT the "/api" base path) before using it in
// Image.network/an audio player. See `NoteAsset.resolveUrl`.

import '../../../../core/network/api_keys.dart';

enum NoteType { text, voice, image, handDraw }

class NoteTextContent {
  final String? plainText;
  final String? htmlContent;
  final String? richTextJson;

  const NoteTextContent({
    this.plainText,
    this.htmlContent,
    this.richTextJson,
  });
}

/// One uploaded file attached to a Voice or Image note.
/// Mirrors the backend's `NoteAssetItemResponse` exactly.
class NoteAsset {
  final String id;
  final String assetType; // 'Image' | 'Audio' (backend enum: Image=0, Audio=1)
  final String fileName;
  final String storageUrl; // relative, e.g. "/uploads/notes/voice/xxx.wav"
  final String mimeType;
  final int sizeInBytes;
  final int? durationSeconds;

  const NoteAsset({
    required this.id,
    required this.assetType,
    required this.fileName,
    required this.storageUrl,
    required this.mimeType,
    required this.sizeInBytes,
    this.durationSeconds,
  });

  bool get isAudio => assetType.toLowerCase() == 'audio';
  bool get isImage => assetType.toLowerCase() == 'image';

  factory NoteAsset.fromJson(Map<String, dynamic> json) {
    String mapAssetType(dynamic v) {
      final t = v.toString();
      if (t == '1' || t.toLowerCase() == 'audio') return 'Audio';
      return 'Image'; // '0' or 'image' or anything unrecognised
    }

    return NoteAsset(
      id: json['id']?.toString() ?? '',
      assetType: mapAssetType(json['assetType']),
      fileName: json['fileName'] ?? '',
      storageUrl: json['storageUrl'] ?? '',
      mimeType: json['mimeType'] ?? '',
      sizeInBytes: json['sizeInBytes'] ?? 0,
      durationSeconds: json['durationSeconds'] as int?,
    );
  }

  /// `storageUrl` is relative to the API's HOST, not its "/api" base path
  /// (e.g. backend saves to wwwroot and returns "/uploads/notes/...").
  /// Pass just the scheme+host here — e.g. `NoteAsset.resolveUrl('https://your-api-host.com')`.
  /// ⚠️ Update `ApiEndpoints`/wherever your host constant lives and use that
  /// instead of a hardcoded value.
  String resolveUrl(String apiHost) {
    if (storageUrl.startsWith('http')) return storageUrl;
    final host = apiHost.endsWith('/') ? apiHost.substring(0, apiHost.length - 1) : apiHost;
    final path = storageUrl.startsWith('/') ? storageUrl : '/$storageUrl';
    return '$host$path';
  }
}

class NoteModel {
  final String  id;
  final String  title;
  final String  type;       // 'Text' | 'Voice' | 'Image' | 'HandDraw'
  final bool    isPinned;
  final String  spaceId;
  final int     workspaceId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Text note content
  final NoteTextContent? text;
  String? get plainText => text?.plainText;

  // Voice note
  final String? voiceTranscriptText;

  // Image note
  final String? imageOcrText;
  final String? imageCaption;

  // HandDraw note
  final String? handDrawJson;
  final String? handDrawExtractedText;

  // Uploaded files (populated for Voice/Image notes)
  final List<NoteAsset> assets;

  const NoteModel({
    required this.id,
    required this.title,
    required this.type,
    required this.isPinned,
    required this.spaceId,
    required this.workspaceId,
    this.createdAt,
    this.updatedAt,
    this.text,
    this.voiceTranscriptText,
    this.imageOcrText,
    this.imageCaption,
    this.handDrawJson,
    this.handDrawExtractedText,
    this.assets = const [],
  });

  /// The audio file for a Voice note, if the API has finished saving one.
  NoteAsset? get audioAsset {
    for (final a in assets) {
      if (a.isAudio) return a;
    }
    return null;
  }

  /// All image files for an Image note (the API/design allows more than one).
  List<NoteAsset> get imageAssets => assets.where((a) => a.isImage).toList();

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    // 💡 دالة صغيرة عشان نحول الـ Enum (الأرقام) اللي راجعة من الباك إند لنص مفهوووم
    // Backend enum: Text=0, HandDraw=1, Voice=2, Image=3
    String mapType(dynamic typeVal) {
      final t = typeVal.toString();
      if (t == '0' || t.toLowerCase() == 'text')     return 'Text';
      if (t == '1' || t.toLowerCase() == 'handdraw') return 'HandDraw'; // ✅ FIX: كان 'Voice'
      if (t == '2' || t.toLowerCase() == 'voice')    return 'Voice';    // ✅ FIX: كان 'Image'
      if (t == '3' || t.toLowerCase() == 'image')    return 'Image';    // ✅ FIX: كان 'HandDraw'
      return 'Text'; // القيمة الافتراضية
    }

    return NoteModel(
      id:          json[ApiKeys.id]?.toString() ?? '',
      title:       json[ApiKeys.title] ?? '',
      type:        mapType(json[ApiKeys.type]),
      isPinned:    json[ApiKeys.isPinned] ?? false,
      spaceId:     json[ApiKeys.spaceId]?.toString() ?? '',
      workspaceId: json[ApiKeys.workspaceId] ?? 0,
      createdAt: json[ApiKeys.createdAt] != null
          ? DateTime.tryParse(json[ApiKeys.createdAt])
          : null,
      updatedAt: json[ApiKeys.updatedAt] != null
          ? DateTime.tryParse(json[ApiKeys.updatedAt])
          : null,

      // بنقرا الداتا مباشرة من الـ JSON الرئيسي (السطح) لأن الرد Flat
      text: NoteTextContent(
        plainText:    json[ApiKeys.plainText],
        htmlContent:  json[ApiKeys.htmlContent],
        richTextJson: json[ApiKeys.richTextJson],
      ),
      voiceTranscriptText:   json[ApiKeys.transcriptText],
      imageOcrText:          json[ApiKeys.ocrText],
      imageCaption:          json[ApiKeys.caption], // عدلناها عشان تقرا من السطح
      handDrawJson:          json[ApiKeys.drawingJson],
      handDrawExtractedText: json[ApiKeys.extractedText],
      // NOTE: if your `ApiKeys` class has a constant for this (e.g.
      // `ApiKeys.assets`), use it instead of the literal 'assets' below.
      assets: (json['assets'] as List? ?? [])
          .map((e) => NoteAsset.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// النص القابل للعرض — بيرجع أول محتوى متاح
  String get previewText {
    if (text?.plainText?.isNotEmpty == true) return text!.plainText!;
    if (voiceTranscriptText?.isNotEmpty == true) return voiceTranscriptText!;
    if (imageCaption?.isNotEmpty == true) return imageCaption!;
    if (handDrawExtractedText?.isNotEmpty == true) return handDrawExtractedText!;
    return '';
  }
}
