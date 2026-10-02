import 'dart:ui';

enum DrawingTool { pointer, draw, highlight, eraser }

class DrawingStroke {
  final List<Offset> points;
  final Color color;
  final double width;
  final double opacity;
  final DrawingTool tool;

  DrawingStroke({
    required this.points,
    required this.color,
    required this.width,
    this.opacity = 1,
    required this.tool,
  });

  Map<String, dynamic> toJson() {
    return {
      't': tool.index,
      'c': color.toARGB32(),
      'w': width,
      'o': opacity,
      'p': points.map((p) => [p.dx, p.dy]).toList(),
    };
  }

  factory DrawingStroke.fromJson(Map<String, dynamic> json) {
    final pointsList = json['p'] as List;
    return DrawingStroke(
      tool: DrawingTool.values[json['t'] as int],
      color: Color(json['c'] as int),
      width: (json['w'] as num).toDouble(),
      opacity: (json['o'] as num).toDouble(),
      points: pointsList.map((p) => Offset((p[0] as num).toDouble(), (p[1] as num).toDouble())).toList(),
    );
  }
}

