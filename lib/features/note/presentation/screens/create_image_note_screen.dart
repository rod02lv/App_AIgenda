// lib/features/note/presentation/screens/create_image_note_screen.dart
//
// Matches "Create Image note" mockup: Take Photo / Gallery pickers, image
// previews with remove, a caption field, and local suggested tag chips.
//
// UPDATED — confirmed against the real backend (NoteRequestValidator.cs):
// Image notes ARE persisted end-to-end now. Each picked image is sent as
// an `Assets[i]` multipart file with AssetType='Image', and the caption
// goes in `Image.Caption`. The API only accepts .jpg/.jpeg/.png
// (image/jpeg, image/png), max 10MB per file — `image_picker`'s
// `imageQuality: 85` re-encodes to JPEG so this is satisfied by default.
// `Image.OcrText` is left blank — it reads as a server-side OCR pipeline
// field, not something to fake client-side.
//
// Tags are still local-only: there's no `tags` field anywhere in the
// backend's `NoteRequest`/`ImagePayload` contract, so they're kept as UI
// state for now (not sent, not persisted).
//
// Package used: `image_picker`. Add to pubspec.yaml:
//   image_picker: ^1.1.0

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../logic/note_cubit/note_cubit.dart';
import '../note_ui_types.dart';

class CreateImageNoteScreen extends StatefulWidget {
  const CreateImageNoteScreen({
    super.key,
    required this.workspaceId,
    required this.spaceId,
    this.accentColor = const Color(0xFF6C5CE7),
  });

  final int workspaceId;
  final String spaceId;

  /// The space's real accent color — defaults to this package's original
  /// hardcoded chrome purple so the screen still works standalone.
  final Color accentColor;

  @override
  State<CreateImageNoteScreen> createState() => _CreateImageNoteScreenState();
}

class _CreateImageNoteScreenState extends State<CreateImageNoteScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _captionController = TextEditingController();
  final List<XFile> _images = [];
  final List<String> _tags = ['Productivity', 'Workspace'];
  bool _saving = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (img != null) setState(() => _images.add(img));
  }

  Future<void> _pickFromGallery() async {
    final imgs = await _picker.pickMultiImage(imageQuality: 85);
    if (imgs.isNotEmpty) setState(() => _images.addAll(imgs));
  }

  void _removeImage(int index) => setState(() => _images.removeAt(index));

  Future<void> _addTagDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.ntNewTag),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: '#tagname')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(AppStrings.ntCancel)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()), child: Text(AppStrings.ntAdd)),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _tags.add(result.replaceAll('#', '')));
    }
  }

  Future<void> _save() async {
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.ntAddAtLeastOneImageFirst)),
      );
      return;
    }

    setState(() => _saving = true);
    final cubit = context.read<NoteCubit>();
    final caption = _captionController.text.trim();
    final title = caption.isNotEmpty ? caption : 'Image note – ${formatFullDate(DateTime.now())}';
    try {
      await cubit.createNoteAndReturn(
        workspaceId: widget.workspaceId,
        spaceId: widget.spaceId,
        title: title,
        type: NoteUiType.image.backendType,
        imageFiles: _images.map((x) => File(x.path)).toList(),
        imageCaption: caption.isNotEmpty ? caption : null,
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppStrings.ntCouldNotSaveNote}: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = NoteUiType.image.color;
    return Scaffold(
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
        title: Text(NoteUiType.image.createScreenTitle, style: const TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.4), width: 1.4, style: BorderStyle.solid),
                color: Colors.white,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _PickerIcon(icon: Icons.camera_alt_outlined, label: AppStrings.ntTakePhoto, color: color, onTap: _takePhoto),
                      const SizedBox(width: 36),
                      _PickerIcon(icon: Icons.image_outlined, label: AppStrings.ntGallery, color: color, onTap: _pickFromGallery),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(AppStrings.ntTapIconToAddImages, style: TextStyle(color: Color(0xFF9A9AAE), fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.ntPreviews, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
                if (_images.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFEDEDF5), borderRadius: BorderRadius.circular(20)),
                    child: Text('${_images.length} Image${_images.length == 1 ? '' : 's'} Selected',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF6B6B80))),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_images.isEmpty)
              Container(
                height: 80,
                alignment: Alignment.center,
              child: Text(AppStrings.ntNoImagesYet, style: TextStyle(color: Color(0xFFB0B0C3))),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (int i = 0; i < _images.length; i++)
                    _ImagePreviewTile(file: File(_images[i].path), onRemove: () => _removeImage(i)),
                ],
              ),
            const SizedBox(height: 22),
            Text(AppStrings.ntNoteCaption, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextField(
                controller: _captionController,
                maxLines: 3,
                minLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Describe your image note… AI will automatically index the content for search.',
                  hintStyle: TextStyle(color: Color(0xFFB0B0C3), fontSize: 13.5),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(AppStrings.ntSuggestedTags, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Color(0xFF9A9AAE))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in _tags)
                  Chip(
                    label: Text('#$tag', style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12.5)),
                    backgroundColor: color.withOpacity(0.1),
                    side: BorderSide.none,
                  ),
                ActionChip(
                label: Text(AppStrings.ntAddNew, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                  backgroundColor: const Color(0xFFFDEDF3),
                  labelStyle: TextStyle(color: color),
                  side: BorderSide.none,
                  onPressed: _addTagDialog,
                ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                icon: _saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.save_rounded),
                label: Text(_saving ? AppStrings.ntSavingEllipsis : AppStrings.ntSaveImageNote, style: const TextStyle(fontWeight: FontWeight.w700)),

              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerIcon extends StatelessWidget {
  const _PickerIcon({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF6B6B80))),
        ],
      ),
    );
  }
}

class _ImagePreviewTile extends StatelessWidget {
  const _ImagePreviewTile({required this.file, required this.onRemove});
  final File file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(file, width: 108, height: 108, fit: BoxFit.cover),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.black.withOpacity(0.55), shape: BoxShape.circle),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
