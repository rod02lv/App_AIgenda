// lib/features/note/presentation/widgets/canvas_painter.dart
//
// Minimal drawing model for the Canvas ("HandDraw") note type: freehand
// strokes, rectangles, ellipses and text labels, all in one flat list so
// they can be undone/redone/serialized in the order they were drawn.
//
// `CanvasDocument.toJson()` is a SUGGESTED shape for `handDrawJson` — the
// field NoteModel already reads back from the API (`handDrawJson`), but
// that NoteRemoteDataSource.createNote() never actually sends on create
// (see create_canvas_note_screen.dart header for the full gap writeup).
// If/when the backend accepts this field, both directions already work:
// `CanvasDocument.fromJson` can re-render a note that round-trips through
// the API, and `CanvasPainter` renders a `CanvasDocument` read-only for
// the note Details screen.

import 'package:flutter/material.dart';

enum CanvasElementType { stroke, rectangle, ellipse, text }

class CanvasElement {
  final CanvasElementType type;
  final List<Offset> points; // used by `stroke`
  final Offset? start; // used by `rectangle` / `ellipse`
  final Offset? end; // used by `rectangle` / `ellipse`
  final String? text; // used by `text`
  final Offset? position; // used by `text`
  final Color color;
  final double strokeWidth;
  final double opacity;

  const CanvasElement({
    required this.type,
    this.points = const [],
    this.start,
    this.end,
    this.text,
    this.position,
    required this.color,
    this.strokeWidth = 3,
    this.opacity = 1,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'points': points.map((p) => [p.dx, p.dy]).toList(),
        'start': start != null ? [start!.dx, start!.dy] : null,
        'end': end != null ? [end!.dx, end!.dy] : null,
        'text': text,
        'position': position != null ? [position!.dx, position!.dy] : null,
        'color': color.value,
        'strokeWidth': strokeWidth,
        'opacity': opacity,
      };

  factory CanvasElement.fromJson(Map<String, dynamic> j) {
    Offset? offsetFrom(dynamic v) => v == null ? null : Offset((v[0] as num).toDouble(), (v[1] as num).toDouble());
    return CanvasElement(
      type: CanvasElementType.values.firstWhere((t) => t.name == j['type'], orElse: () => CanvasElementType.stroke),
      points: (j['points'] as List? ?? [])
          .map((p) => Offset((p[0] as num).toDouble(), (p[1] as num).toDouble()))
          .toList(),
      start: offsetFrom(j['start']),
      end: offsetFrom(j['end']),
      text: j['text'] as String?,
      position: offsetFrom(j['position']),
      color: Color(j['color'] as int? ?? 0xFFF5A623),
      strokeWidth: (j['strokeWidth'] as num?)?.toDouble() ?? 3,
      opacity: (j['opacity'] as num?)?.toDouble() ?? 1,
    );
  }

  /// Rough hit-test used by the eraser tool.
  bool hitTest(Offset point, double radius) {
    switch (type) {
      case CanvasElementType.stroke:
        return points.any((p) => (p - point).distance <= radius);
      case CanvasElementType.rectangle:
      case CanvasElementType.ellipse:
        if (start == null || end == null) return false;
        final rect = Rect.fromPoints(start!, end!).inflate(radius);
        return rect.contains(point);
      case CanvasElementType.text:
        if (position == null) return false;
        return (position! - point).distance <= radius + 20;
    }
  }
}

class CanvasDocument {
  final List<CanvasElement> elements;
  const CanvasDocument(this.elements);

  Map<String, dynamic> toJson() => {'elements': elements.map((e) => e.toJson()).toList()};

  factory CanvasDocument.fromJson(Map<String, dynamic> j) => CanvasDocument(
        (j['elements'] as List? ?? []).map((e) => CanvasElement.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class CanvasPainter extends CustomPainter {
  CanvasPainter({required this.elements, this.inProgress});

  final List<CanvasElement> elements;
  final CanvasElement? inProgress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final el in elements) {
      _paintElement(canvas, el);
    }
    if (inProgress != null) _paintElement(canvas, inProgress!);
  }

  void _paintElement(Canvas canvas, CanvasElement el) {
    final paint = Paint()
      ..color = el.color.withOpacity(el.opacity)
      ..strokeWidth = el.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    switch (el.type) {
      case CanvasElementType.stroke:
        if (el.points.length < 2) {
          if (el.points.isNotEmpty) {
            canvas.drawCircle(el.points.first, el.strokeWidth / 2, paint..style = PaintingStyle.fill);
          }
          return;
        }
        final path = Path()..moveTo(el.points.first.dx, el.points.first.dy);
        for (final p in el.points.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);
        break;
      case CanvasElementType.rectangle:
        if (el.start == null || el.end == null) return;
        canvas.drawRect(Rect.fromPoints(el.start!, el.end!), paint);
        break;
      case CanvasElementType.ellipse:
        if (el.start == null || el.end == null) return;
        canvas.drawOval(Rect.fromPoints(el.start!, el.end!), paint);
        break;
      case CanvasElementType.text:
        if (el.position == null || el.text == null) return;
        final tp = TextPainter(
          text: TextSpan(text: el.text, style: TextStyle(color: el.color, fontSize: 16, fontWeight: FontWeight.w600)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, el.position!);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) =>
      oldDelegate.elements != elements || oldDelegate.inProgress != inProgress;
}
