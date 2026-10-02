import 'dart:convert';

import 'package:talqeen/features/quran/data/models/drawing_stroke_model.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/lesson_draw/moveable_button.dart';
import 'package:flutter/material.dart';

class QuranDrawingBoard extends StatefulWidget {
  const QuranDrawingBoard({
    super.key,
    this.penColor = Colors.red,
    this.highlightColor = Colors.yellow,
  });

  final Color penColor;
  final Color highlightColor;

  @override
  State<QuranDrawingBoard> createState() => _QuranDrawingBoardState();
}

class _QuranDrawingBoardState extends State<QuranDrawingBoard> {
  DrawingTool currentTool = DrawingTool.pointer;

  late Color penColor;
  late Color highlightColor;

  final List<DrawingStroke> strokes = [];

  @override
  void initState() {
    super.initState();

    penColor = widget.penColor;
    highlightColor = widget.highlightColor;
  }

  void startStroke(Offset position) {
    setState(() {
      strokes.add(
        DrawingStroke(
          points: [position],
          tool: currentTool,
          color: currentTool == DrawingTool.highlight
              ? highlightColor
              : penColor,
          width: currentTool == DrawingTool.eraser
              ? 30
              : currentTool == DrawingTool.highlight
              ? 20
              : 4,
          opacity: currentTool == DrawingTool.highlight ? 0.35 : 1,
        ),
      );
    });
  }

  void updateStroke(Offset position) {
    if (strokes.isEmpty) return;

    final lastPoint = strokes.last.points.last;

    if ((position - lastPoint).distance < 2.0) {
      return;
    }

    setState(() {
      strokes.last.points.add(position);
    });
  }

  void clearBoard() {
    setState(() {
      strokes.clear();
    });
  }

  String exportToJson() {
    final List<Map<String, dynamic>> strokesJson = strokes
        .map((s) => s.toJson())
        .toList();

    return jsonEncode(strokesJson);
  }

  void loadFromJson(String jsonString) {
    final List<dynamic> decodedList = jsonDecode(jsonString);

    setState(() {
      strokes.clear();

      strokes.addAll(
        decodedList.map(
          (item) => DrawingStroke.fromJson(item as Map<String, dynamic>),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (currentTool != DrawingTool.pointer)
          GestureDetector(
            onPanStart: (details) {
              startStroke(details.localPosition);
            },
            onPanUpdate: (details) {
              updateStroke(details.localPosition);
            },
            child: CustomPaint(
              painter: DrawingPainter(strokes),
              size: Size.infinite,
            ),
          )
        else
          IgnorePointer(
            child: CustomPaint(
              painter: DrawingPainter(strokes),
              size: Size.infinite,
            ),
          ),

        LessonMoveableButton(
          currentTool: currentTool,

          currentPenColor: penColor,
          currentHighlightColor: highlightColor,

          onPenColorChange: (color) {
            setState(() {
              penColor = color;
            });
          },

          onHighlightColorChange: (color) {
            setState(() {
              highlightColor = color;
            });
          },

          onToolChanged: (tool) {
            setState(() {
              currentTool = tool;
            });
          },

          onClear: clearBoard,
        ),
      ],
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<DrawingStroke> strokes;

  DrawingPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    for (final stroke in strokes) {
      if (stroke.points.isEmpty) {
        continue;
      }

      final paint = Paint()
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.tool == DrawingTool.eraser) {
        paint.blendMode = BlendMode.clear;
        paint.color = Colors.transparent;
      } else {
        paint.color = stroke.color.withValues(alpha: stroke.opacity);
        paint.blendMode = BlendMode.srcOver;
      }

      final path = Path();

      path.moveTo(stroke.points.first.dx, stroke.points.first.dy);

      for (int i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }

      canvas.drawPath(path, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    return true;
  }
}
