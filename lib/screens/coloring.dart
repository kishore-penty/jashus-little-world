import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart' show jashuInk, jashuLavender, jashuPurple;

const pictureNames = <String>[
  'Flower Garden', 'Rainbow', 'Happy Fish', 'Cozy House',
  'Butterfly', 'Balloons', 'Apple Tree', 'Space Rocket', 'Free Drawing',
];

class PaintStroke {
  final Color color;
  final double width;
  final List<Offset> points;
  PaintStroke(this.color, this.width, this.points);

  Map<String, dynamic> toJson() => {
    'color': color.toARGB32(), 'width': width,
    'points': points.map((p) => [p.dx, p.dy]).toList(),
  };

  static PaintStroke? fromJson(Object? data) {
    if (data is! Map) return null;
    final color = data['color'];
    final width = data['width'];
    final rawPoints = data['points'];
    if (color is! int || width is! num || rawPoints is! List) return null;
    final points = <Offset>[];
    for (final value in rawPoints) {
      if (value is List && value.length == 2 &&
          value[0] is num && value[1] is num) {
        points.add(Offset((value[0] as num).toDouble(),
          (value[1] as num).toDouble()));
      }
    }
    return PaintStroke(Color(color), width.toDouble(), points);
  }
}

class _ArtRegion {
  final Path path;
  const _ArtRegion(this.path);
}

Path oval(double left, double top, double width, double height) => Path()
  ..addOval(Rect.fromLTWH(left, top, width, height));
Path rect(double left, double top, double width, double height) => Path()
  ..addRect(Rect.fromLTWH(left, top, width, height));
Path polygon(List<Offset> points) => Path()
  ..addPolygon(points, true);

Path rainbowBand(double radius) {
  final outer = Rect.fromLTRB(180-radius, 110, 180+radius, 110+radius*2);
  final innerRadius = radius - 18;
  final inner = Rect.fromLTRB(180-innerRadius, 110+18,
    180+innerRadius, 110+18+innerRadius*2);
  return Path()
    ..addArc(outer, math.pi, math.pi)
    ..addArc(inner, 0, -math.pi)
    ..close();
}

List<_ArtRegion> pictureRegions(int picture) {
  final regions = <_ArtRegion>[];
  void add(Path path) => regions.add(_ArtRegion(path));
  switch (picture) {
    case 0:
      for (var i = 0; i < 8; i++) {
        final a = 2 * math.pi * i / 8;
        add(oval(180+math.cos(a)*65-30, 157+math.sin(a)*63-30, 60, 60));
      }
      add(oval(145, 123, 70, 70));
      add(rect(173, 225, 15, 142));
      add(oval(105, 275, 77, 37));
      add(oval(181, 304, 77, 37));
      break;
    case 1:
      for (final r in [145.0, 126.0, 107.0, 88.0, 69.0, 50.0]) {
        add(rainbowBand(r));
      }
      add(oval(42, 221, 95, 62));
      add(oval(235, 221, 95, 62));
      break;
    case 2:
      add(polygon([const Offset(83, 221), const Offset(19, 162),
        const Offset(19, 280)]));
      add(oval(65, 158, 238, 130));
      add(polygon([const Offset(172, 165), const Offset(208, 119),
        const Offset(230, 168)]));
      add(oval(216, 207, 20, 20));
      for (var i = 0; i < 4; i++) {
        add(oval(45+i*54, 58+i%2*12, 17, 17));
      }
      break;
    case 3:
      add(rect(88, 201, 190, 180));
      add(polygon([const Offset(65, 203), const Offset(185, 85),
        const Offset(302, 203)]));
      add(rect(162, 290, 48, 91));
      add(rect(108, 235, 47, 46));
      add(rect(223, 235, 38, 46));
      add(oval(32, 56, 73, 38));
      break;
    case 4:
      add(oval(48, 117, 132, 121));
      add(oval(180, 117, 132, 121));
      add(oval(75, 227, 110, 116));
      add(oval(175, 227, 110, 116));
      add(oval(165, 115, 30, 235));
      add(oval(105, 174, 26, 26));
      add(oval(229, 174, 26, 26));
      break;
    case 5:
      add(oval(49, 82, 112, 144));
      add(oval(183, 57, 112, 144));
      add(oval(124, 210, 115, 148));
      break;
    case 6:
      add(rect(156, 220, 51, 176));
      add(oval(49, 93, 148, 150));
      add(oval(167, 93, 148, 150));
      add(oval(103, 49, 152, 176));
      for (final p in [const Offset(94,156), const Offset(238,144),
        const Offset(159,100), const Offset(192,205)]) {
        add(oval(p.dx-13, p.dy-13, 26, 26));
      }
      break;
    case 7:
      add(oval(119, 92, 122, 242));
      add(polygon([const Offset(119, 149), const Offset(180, 42),
        const Offset(241, 149)]));
      add(polygon([const Offset(120, 249), const Offset(67, 322),
        const Offset(120, 305)]));
      add(polygon([const Offset(240, 249), const Offset(293, 322),
        const Offset(240, 305)]));
      add(oval(150, 159, 60, 60));
      add(polygon([const Offset(155, 333), const Offset(181, 415),
        const Offset(206, 333)]));
      break;
    default:
      break;
  }
  return regions;
}

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({super.key});
  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _UndoStep {
  final bool stroke;
  final int region;
  final int? previousColor;
  _UndoStep.stroke() : stroke = true, region = -1, previousColor = null;
  _UndoStep.fill(this.region, this.previousColor) : stroke = false;
}

class _ColoringScreenState extends State<ColoringScreen> {
  final colors = const <Color>[
    Colors.pink, Colors.red, Colors.deepOrange, Colors.amber,
    Colors.yellow, Colors.lightGreen, Colors.green, Colors.lightBlue,
    Colors.blue, Colors.deepPurple, Colors.brown, Colors.black,
  ];
  int picture = 0;
  Color chosenColor = Colors.pink;
  bool fillMode = true;
  double brushSize = 10;
  List<PaintStroke> strokes = [];
  Map<int, int> filled = {};
  PaintStroke? activeStroke;
  final List<_UndoStep> undoHistory = [];

  @override
  void initState() { super.initState(); loadPicture(0); }

  String keyFor(int value) => 'jashu_coloring_v3_$value';

  Future<void> loadPicture(int target) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(keyFor(target));
      final loadedStrokes = <PaintStroke>[];
      final loadedFills = <int, int>{};
      if (value != null) {
        final json = jsonDecode(value);
        if (json is Map) {
          final strokeData = json['strokes'];
          if (strokeData is List) {
            for (final v in strokeData) {
              final stroke = PaintStroke.fromJson(v);
              if (stroke != null) loadedStrokes.add(stroke);
            }
          }
          final fillData = json['fills'];
          if (fillData is Map) {
            for (final e in fillData.entries) {
              final idx = int.tryParse(e.key.toString());
              if (idx != null && e.value is int) {
                loadedFills[idx] = e.value as int;
              }
            }
          }
        }
      }
      if (!mounted || target != picture) return;
      setState(() { strokes = loadedStrokes; filled = loadedFills;
        activeStroke = null; undoHistory.clear(); });
    } catch (_) { /* Start with a fresh page if saved data is invalid. */ }
  }

  Future<void> savePicture({bool showMessage = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyFor(picture), jsonEncode({
      'strokes': strokes.map((s) => s.toJson()).toList(),
      'fills': filled.map((k, v) => MapEntry(k.toString(), v)),
    }));
    if (showMessage && mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your coloring is saved on this device!')));
  }

  Future<void> changePicture(int next) async {
    await savePicture();
    if (!mounted) return;
    setState(() => picture = next);
    await loadPicture(next);
  }

  Offset normalized(Offset input, Size size) {
    final scale = math.min(size.width / 360, size.height / 460);
    final dx = (size.width - 360 * scale) / 2;
    final dy = (size.height - 460 * scale) / 2;
    return Offset((input.dx - dx) / scale, (input.dy - dy) / scale);
  }

  void fillAt(Offset local, Size size) {
    final position = normalized(local, size);
    final regions = pictureRegions(picture);
    for (var i = regions.length - 1; i >= 0; i--) {
      if (regions[i].path.contains(position)) {
        final previous = filled[i];
        setState(() {
          filled[i] = chosenColor.toARGB32();
          undoHistory.add(_UndoStep.fill(i, previous));
        });
        savePicture();
        return;
      }
    }
  }

  void startDrawing(Offset local, Size size) => setState(() {
    activeStroke = PaintStroke(chosenColor, brushSize, [normalized(local, size)]);
  });

  void continueDrawing(Offset local, Size size) {
    if (activeStroke == null) return;
    setState(() => activeStroke!.points.add(normalized(local, size)));
  }

  void stopDrawing() {
    if (activeStroke == null) return;
    setState(() {
      strokes.add(activeStroke!);
      activeStroke = null;
      undoHistory.add(_UndoStep.stroke());
    });
    savePicture();
  }

  void undo() {
    if (undoHistory.isEmpty) return;
    final operation = undoHistory.removeLast();
    setState(() {
      if (operation.stroke) {
        if (strokes.isNotEmpty) strokes.removeLast();
      } else if (operation.previousColor == null) {
        filled.remove(operation.region);
      } else {
        filled[operation.region] = operation.previousColor!;
      }
    });
    savePicture();
  }

  Future<void> clear() async {
    setState(() { strokes.clear(); filled.clear(); activeStroke = null;
      undoHistory.clear(); });
    await savePicture();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.fromLTRB(15, 10, 15, 4), child: Row(children: [
      const Expanded(child: Text('Magic Coloring', style: TextStyle(
        fontSize: 23, fontWeight: FontWeight.w900, color: jashuInk))),
      IconButton(tooltip: 'Undo', onPressed: undoHistory.isEmpty ? null : undo,
        icon: const Icon(Icons.undo_rounded)),
      IconButton(tooltip: 'Clear page', onPressed: clear,
        icon: const Icon(Icons.delete_outline_rounded)),
      IconButton(tooltip: 'Save drawing', onPressed: () => savePicture(showMessage: true),
        icon: const Icon(Icons.save_rounded)),
    ])),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonFormField<int>(
        initialValue: picture,
        decoration: const InputDecoration(border: OutlineInputBorder(),
          isDense: true, labelText: 'Choose a coloring page'),
        items: [for (var i = 0; i < pictureNames.length; i++)
          DropdownMenuItem(value: i, child: Text(pictureNames[i]))],
        onChanged: (value) { if (value != null) changePicture(value); },
      )),
    const SizedBox(height: 6),
    Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
      ChoiceChip(label: const Text('Tap to fill'), selected: fillMode,
        onSelected: (_) => setState(() => fillMode = true)),
      ChoiceChip(label: const Text('Free draw'), selected: !fillMode,
        onSelected: (_) => setState(() => fillMode = false)),
      if (!fillMode) SizedBox(width: 115, child: Slider(
        value: brushSize, min: 4, max: 25,
        onChanged: (v) => setState(() => brushSize = v))),
    ]),
    Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: LayoutBuilder(builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        return Container(
          decoration: BoxDecoration(color: Colors.white,
            border: Border.all(color: jashuLavender, width: 3),
            borderRadius: BorderRadius.circular(20)),
          child: ClipRRect(borderRadius: BorderRadius.circular(18),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: fillMode ? (details) => fillAt(details.localPosition, size) : null,
              onPanStart: fillMode ? null :
                (details) => startDrawing(details.localPosition, size),
              onPanUpdate: fillMode ? null :
                (details) => continueDrawing(details.localPosition, size),
              onPanEnd: fillMode ? null : (_) => stopDrawing(),
              child: CustomPaint(painter: ColoringCanvas(picture, filled,
                [...strokes, if (activeStroke != null) activeStroke!]),
                child: const SizedBox.expand()),
            )),
        );
      }))),
    SizedBox(height: 62, child: ListView(scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [for (final color in colors)
        Padding(padding: const EdgeInsets.all(5),
          child: GestureDetector(onTap: () => setState(() => chosenColor = color),
            child: Container(width: 42, height: 42,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle,
                border: Border.all(color: chosenColor == color
                  ? jashuPurple : Colors.white, width: 4)),
              child: chosenColor == color
                ? const Icon(Icons.check_rounded, color: Colors.white)
                : null))),
      ])),
    const Padding(padding: EdgeInsets.only(bottom: 6),
      child: Text('Coloring pages are saved on this device.',
        style: TextStyle(fontSize: 12, color: jashuPurple))),
  ]);
}

class ColoringCanvas extends CustomPainter {
  final int template;
  final Map<int, int> fills;
  final List<PaintStroke> strokes;
  ColoringCanvas(this.template, this.fills, this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.white, BlendMode.src);
    final scale = math.min(size.width / 360, size.height / 460);
    final dx = (size.width - 360 * scale) / 2;
    final dy = (size.height - 460 * scale) / 2;
    canvas.save(); canvas.translate(dx, dy); canvas.scale(scale);
    final regions = pictureRegions(template);
    for (var i = 0; i < regions.length; i++) {
      canvas.drawPath(regions[i].path, Paint()
        ..color = Color(fills[i] ?? Colors.white.toARGB32())
        ..style = PaintingStyle.fill);
    }
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.width / 2,
          Paint()..color = stroke.color);
      } else {
        final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (final point in stroke.points.skip(1)) {
          path.lineTo(point.dx, point.dy);
        }
        canvas.drawPath(path, paint);
      }
    }
    final outline = Paint()..color = const Color(0xFF514069)
      ..strokeWidth = 3.5..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final item in regions) { canvas.drawPath(item.path, outline); }
    if (template == 0) {
      canvas.drawLine(const Offset(179, 210), const Offset(179, 365), outline);
    } else if (template == 4) {
      canvas.drawLine(const Offset(173, 125), const Offset(144, 80), outline);
      canvas.drawLine(const Offset(188, 125), const Offset(218, 80), outline);
    } else if (template == 5) {
      canvas.drawLine(const Offset(105, 224), const Offset(150, 392), outline);
      canvas.drawLine(const Offset(238, 202), const Offset(201, 383), outline);
      canvas.drawLine(const Offset(179, 355), const Offset(174, 414), outline);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ColoringCanvas oldDelegate) => true;
}
