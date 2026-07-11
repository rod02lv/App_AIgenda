// lib/features/note/presentation/screens/create_canvas_note_screen.dart
//
// Matches "Create Canvas" mockup: pen/marker/shape/text tools, a color
// swatch, eraser, undo/redo, +/- zoom, and a Save Canvas button.
//
// Scope note on "Infinite Workspace": true two-finger pan+zoom over a
// canvas that also needs to capture single-finger freehand drawing is
// prone to gesture conflicts, so this implementation keeps the canvas
// generously large (1600x1600) and uses the +/- buttons to scale the
// whole canvas in/out (zooming out reveals more of it). Free panning via
// touch was scoped out to keep drawing reliable — the emoji-of-a-magnifier
// button resets zoom back to 100%.
//
// ⚠️ BACKEND GAP (read this before wiring a real upload):
// UPDATED — confirmed against the real backend (Contracts/note/
// HandDrawPayload.cs): `HandDraw.DrawingJson` is a plain required string
// field (no file upload needed for Canvas notes), and it IS sent now via
// `CanvasDocument(_elements).toJson()` (see canvas_painter.dart). Any
// consumer of `handDrawJson` that expects this exact shape (e.g.
// NoteDetailsScreen's `_CanvasContent`) will be able to redraw it.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../logic/note_cubit/note_cubit.dart';
import '../note_ui_types.dart';
import '../widgets/canvas_painter.dart';

enum _ActiveTool { pen, marker, shape, text, eraser }

const List<Color> _kPalette = [
  Color(0xFFF5A623),
  Color(0xFF1A1A2E),
  Color(0xFFEC4899),
  Color(0xFF3B82F6),
  Color(0xFF22C55E),
  Color(0xFFEF4444),
];

class CreateCanvasNoteScreen extends StatefulWidget {
  const CreateCanvasNoteScreen({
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
  State<CreateCanvasNoteScreen> createState() => _CreateCanvasNoteScreenState();
}

class _CreateCanvasNoteScreenState extends State<CreateCanvasNoteScreen> {
  static const _canvasSize = 1600.0;

  final List<CanvasElement> _elements = [];
  final List<CanvasElement> _redoStack = [];
  CanvasElement? _inProgress;

  _ActiveTool _tool = _ActiveTool.pen;
  ShapeKindHolder _shapeKind = ShapeKindHolder.rectangle;
  Color _color = _kPalette.first;
  double _scale = 0.45; // start zoomed out so the 1600x1600 canvas is visible
  bool _saving = false;

  double get _strokeWidth => switch (_tool) {
        _ActiveTool.pen => 3,
        _ActiveTool.marker => 12,
        _ActiveTool.eraser => 22,
        _ => 3,
      };

  double get _opacity => _tool == _ActiveTool.marker ? 0.45 : 1;

  Offset _toCanvasSpace(Offset local) => local / _scale;

  void _onPanStart(DragStartDetails details) {
    final p = _toCanvasSpace(details.localPosition);
    setState(() {
      _redoStack.clear();
      switch (_tool) {
        case _ActiveTool.pen:
        case _ActiveTool.marker:
          _inProgress = CanvasElement(
            type: CanvasElementType.stroke,
            points: [p],
            color: _color,
            strokeWidth: _strokeWidth,
            opacity: _opacity,
          );
          break;
        case _ActiveTool.shape:
          _inProgress = CanvasElement(
            type: _shapeKind == ShapeKindHolder.rectangle ? CanvasElementType.rectangle : CanvasElementType.ellipse,
            start: p,
            end: p,
            color: _color,
            strokeWidth: 3,
          );
          break;
        case _ActiveTool.eraser:
          _elements.removeWhere((el) => el.hitTest(p, 18));
          break;
        case _ActiveTool.text:
          break; // handled on tap, not pan
      }
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final p = _toCanvasSpace(details.localPosition);
    setState(() {
      switch (_tool) {
        case _ActiveTool.pen:
        case _ActiveTool.marker:
          if (_inProgress != null) {
            _inProgress = CanvasElement(
              type: CanvasElementType.stroke,
              points: [..._inProgress!.points, p],
              color: _color,
              strokeWidth: _strokeWidth,
              opacity: _opacity,
            );
          }
          break;
        case _ActiveTool.shape:
          if (_inProgress != null) {
            _inProgress = CanvasElement(
              type: _inProgress!.type,
              start: _inProgress!.start,
              end: p,
              color: _color,
              strokeWidth: 3,
            );
          }
          break;
        case _ActiveTool.eraser:
          _elements.removeWhere((el) => el.hitTest(p, 18));
          break;
        case _ActiveTool.text:
          break;
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_inProgress != null) {
      setState(() {
        _elements.add(_inProgress!);
        _inProgress = null;
      });
    }
  }

  Future<void> _onTapUp(TapUpDetails details) async {
    if (_tool != _ActiveTool.text) return;
    final p = _toCanvasSpace(details.localPosition);
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.ntAddTextDialog),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(AppStrings.ntCancel)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()), child: Text(AppStrings.ntAdd)),
        ],
      ),
    );
    if (text != null && text.isNotEmpty) {
      setState(() {
        _elements.add(CanvasElement(type: CanvasElementType.text, position: p, text: text, color: _color));
      });
    }
  }

  void _undo() {
    if (_elements.isEmpty) return;
    setState(() => _redoStack.add(_elements.removeLast()));
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() => _elements.add(_redoStack.removeLast()));
  }

  void _zoom(double delta) => setState(() => _scale = (_scale + delta).clamp(0.25, 2.0));
  void _resetZoom() => setState(() => _scale = 0.45);

  Future<void> _openColorPicker() async {
    final picked = await showModalBottomSheet<Color>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final c in _kPalette)
                InkWell(
                  onTap: () => Navigator.of(sheetContext).pop(c),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: c == _color ? Border.all(color: Colors.black26, width: 2) : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _color = picked);
  }

  Future<void> _save() async {
    if (_elements.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.ntDrawBeforeSaving)),
      );
      return;
    }

    setState(() => _saving = true);
    final cubit = context.read<NoteCubit>();
    final title = 'Canvas note – ${formatFullDate(DateTime.now())}';
    try {
      await cubit.createNoteAndReturn(
        workspaceId: widget.workspaceId,
        spaceId: widget.spaceId,
        title: title,
        type: NoteUiType.canvas.backendType,
        handDrawJson: jsonEncode(CanvasDocument(_elements).toJson()),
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
    final color = NoteUiType.canvas.color;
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
        title: Text(AppStrings.ntNewCanvas, style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w700)),

        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(AppStrings.ntDraft, style: TextStyle(color: Color(0xFF9A9AAE), fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Text(AppStrings.ntInfiniteWorkspace,
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Color(0xFF9A9AAE))),
                  ),
                  Row(
                    children: [
                      _RoundIconButton(icon: Icons.add, onTap: () => _zoom(0.15)),
                      const SizedBox(width: 8),
                      _RoundIconButton(icon: Icons.remove, onTap: () => _zoom(-0.15)),
                      const SizedBox(width: 8),
                      _RoundIconButton(icon: Icons.center_focus_strong_outlined, onTap: _resetZoom),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                child: InteractiveViewer(
                  panEnabled: false,
                  scaleEnabled: false,
                  constrained: false,
                  minScale: 0.25,
                  maxScale: 2.0,
                  child: SizedBox(
                    width: _canvasSize * _scale,
                    height: _canvasSize * _scale,
                    child: GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      onTapUp: _onTapUp,
                      child: Container(
                        color: const Color(0xFFF1F1F8),
                        child: Transform.scale(
                          scale: _scale,
                          alignment: Alignment.topLeft,
                          child: SizedBox(
                            width: _canvasSize,
                            height: _canvasSize,
                            child: CustomPaint(
                              painter: CanvasPainter(elements: _elements, inProgress: _inProgress),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildToolbar(color),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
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
                  label: Text(_saving ? AppStrings.ntSavingEllipsis : AppStrings.ntSaveCanvas, style: const TextStyle(fontWeight: FontWeight.w700)),

                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(Color accent) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ToolIcon(icon: Icons.edit_outlined, active: _tool == _ActiveTool.pen, accent: accent, onTap: () => setState(() => _tool = _ActiveTool.pen)),
          _ToolIcon(icon: Icons.brush_outlined, active: _tool == _ActiveTool.marker, accent: accent, onTap: () => setState(() => _tool = _ActiveTool.marker)),
          _ToolIcon(
            icon: Icons.category_outlined,
            active: _tool == _ActiveTool.shape,
            accent: accent,
            onTap: () => setState(() {
              if (_tool == _ActiveTool.shape) {
                _shapeKind = _shapeKind == ShapeKindHolder.rectangle ? ShapeKindHolder.ellipse : ShapeKindHolder.rectangle;
              }
              _tool = _ActiveTool.shape;
            }),
          ),
          _ToolIcon(icon: Icons.title_rounded, active: _tool == _ActiveTool.text, accent: accent, onTap: () => setState(() => _tool = _ActiveTool.text)),
          InkWell(
            onTap: _openColorPicker,
            customBorder: const CircleBorder(),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
            ),
          ),
          Container(width: 1, height: 24, color: const Color(0xFFEDEDF5)),
          _ToolIcon(icon: Icons.auto_fix_off_outlined, active: _tool == _ActiveTool.eraser, accent: accent, onTap: () => setState(() => _tool = _ActiveTool.eraser)),
          IconButton(icon: const Icon(Icons.undo_rounded, size: 20), onPressed: _elements.isEmpty ? null : _undo),
          IconButton(icon: const Icon(Icons.redo_rounded, size: 20), onPressed: _redoStack.isEmpty ? null : _redo),
        ],
      ),
    );
  }
}

enum ShapeKindHolder { rectangle, ellipse }

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: const Color(0xFF6B6B80)),
      ),
    );
  }
}

class _ToolIcon extends StatelessWidget {
  const _ToolIcon({required this.icon, required this.active, required this.accent, required this.onTap});
  final IconData icon;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: active ? accent.withOpacity(0.15) : Colors.transparent, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: active ? accent : const Color(0xFF6B6B80)),
      ),
    );
  }
}
