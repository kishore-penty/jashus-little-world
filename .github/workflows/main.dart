import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() { WidgetsFlutterBinding.ensureInitialized(); runApp(const JashuApp()); }

const ink = Color(0xFF40345C);
const lavender = Color(0xFFEDE3FF);
const peach = Color(0xFFFFE7D6);
const mint = Color(0xFFDDF8E9);
const cream = Color(0xFFFFFAF4);

class JashuApp extends StatelessWidget {
  const JashuApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: "Jashu's Little World", debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B69C8)),
      textTheme: const TextTheme(headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: ink),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, color: ink),
        bodyLarge: TextStyle(color: ink))),
    home: const HomeScreen(),
  );
}

class VideoItem {
  final String id, title;
  const VideoItem(this.id, this.title);
  String get packed => '$id|$title';
  static VideoItem? parse(String value) {
    final p = value.split('|');
    if (p.length < 2 || !RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(p.first)) return null;
    return VideoItem(p.first, p.sublist(1).join('|'));
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0, minutes = 20;
  List<VideoItem> videos = [];
  Timer? timer;
  DateTime? sessionStart;
  bool timeUp = false;
  @override void initState() { super.initState(); _load(); sessionStart = DateTime.now(); timer = Timer.periodic(const Duration(seconds: 10), (_) => _checkTime()); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { videos = (p.getStringList('approvedVideos') ?? []).map(VideoItem.parse).whereType<VideoItem>().toList(); minutes = p.getInt('minutes') ?? 20; });
  }
  void _checkTime() { if (!mounted || sessionStart == null) return; if (DateTime.now().difference(sessionStart!).inMinutes >= minutes) setState(() => timeUp = true); }
  Future<void> _parent() async {
    final ok = await adultGate(context);
    if (!ok || !mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ParentScreen(videos: videos, minutes: minutes)));
    await _load();
    if (mounted) setState(() { sessionStart = DateTime.now(); timeUp = false; });
  }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final screens = <Widget>[const WelcomePage(), VideosPage(videos: videos), const ColoringPage(), const RhymesPage(), const LearnPage()];
    return Scaffold(
      appBar: AppBar(backgroundColor: cream, title: const Text('🌈 Jashu’s Little World', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: ink)),
        actions: [IconButton(tooltip: 'Parents', onPressed: _parent, icon: const Icon(Icons.admin_panel_settings_outlined))]),
      body: SafeArea(child: timeUp ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🌙', style: TextStyle(fontSize: 84)), const Text('Time for a little break!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: ink), textAlign: TextAlign.center),
        const SizedBox(height: 16), const Text('Rest your eyes, stretch, and play away from the screen.', textAlign: TextAlign.center),
        const SizedBox(height: 24), FilledButton(onPressed: _parent, child: const Text('Parent settings'))]))) : screens[tab]),
      bottomNavigationBar: timeUp ? null : NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.smart_display_rounded), label: 'Videos'),
        NavigationDestination(icon: Icon(Icons.palette_rounded), label: 'Color'),
        NavigationDestination(icon: Icon(Icons.music_note_rounded), label: 'Rhymes'),
        NavigationDestination(icon: Icon(Icons.extension_rounded), label: 'Learn'),
      ]),
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    Container(padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(30)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('✨ HELLO, LITTLE STAR!', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF7B55AD))),
      SizedBox(height: 12), Text('Let’s play, learn & shine!', style: TextStyle(fontSize: 31, fontWeight: FontWeight.w900, color: ink)),
      SizedBox(height: 12), Text('🦋   🐻   🌻   🌈', style: TextStyle(fontSize: 43)),
    ])),
    const SizedBox(height: 25), const Text('Pick an adventure', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ink)),
    const SizedBox(height: 12),
    const Row(children: [Expanded(child: AdventureCard('🎬', 'Little Reels', 'Parent-picked videos', peach)), SizedBox(width: 12), Expanded(child: AdventureCard('🎨', 'Magic Colors', 'Paint with your finger', mint))]),
    const SizedBox(height: 12), const Row(children: [Expanded(child: AdventureCard('🎵', 'Sing Along', '3 languages', lavender)), SizedBox(width: 12), Expanded(child: AdventureCard('🧩', 'Play & Learn', 'Fun tiny challenges', Color(0xFFFFF2C9)))]),
    const SizedBox(height: 24), const Text('💛 Made for little hands, with grown-up guidance.', textAlign: TextAlign.center),
  ]);
}
class AdventureCard extends StatelessWidget {
  final String emoji, title, subtitle; final Color color;
  const AdventureCard(this.emoji, this.title, this.subtitle, this.color, {super.key});
  @override Widget build(BuildContext context) => Container(height: 158, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(emoji, style: const TextStyle(fontSize: 38)), const Spacer(), Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ink)),
    Text(subtitle, style: const TextStyle(fontSize: 12, color: ink))]));
}

class VideosPage extends StatefulWidget {
  final List<VideoItem> videos;
  const VideosPage({required this.videos, super.key});
  @override State<VideosPage> createState() => _VideosPageState();
}
class _VideosPageState extends State<VideosPage> {
  int index = 0;
  @override Widget build(BuildContext context) {
    if (widget.videos.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(25), child: Column(mainAxisSize: MainAxisSize.min, children: [Text('🎬', style: TextStyle(fontSize: 72)), SizedBox(height: 12), Text('Your video garden is waiting!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900), textAlign: TextAlign.center), SizedBox(height: 10), Text('Ask a grown-up to add approved YouTube videos in Parent settings.', textAlign: TextAlign.center)])));
    return PageView.builder(scrollDirection: Axis.vertical, itemCount: widget.videos.length, onPageChanged: (i) => setState(() => index = i), itemBuilder: (context, i) => VideoTile(key: ValueKey(widget.videos[i].id), video: widget.videos[i], active: i == index));
  }
}
class VideoTile extends StatefulWidget {
  final VideoItem video; final bool active;
  const VideoTile({required this.video, required this.active, super.key});
  @override State<VideoTile> createState() => _VideoTileState();
}
class _VideoTileState extends State<VideoTile> {
  late YoutubePlayerController controller;
  @override void initState() { super.initState(); controller = YoutubePlayerController.fromVideoId(videoId: widget.video.id, autoPlay: false, params: const YoutubePlayerParams(showControls: true, showFullscreenButton: true, enableJavaScript: true, strictRelatedVideos: true)); }
  @override void didUpdateWidget(covariant VideoTile oldWidget) { super.didUpdateWidget(oldWidget); if (!widget.active) controller.pauseVideo(); }
  @override void dispose() { controller.close(); super.dispose(); }
  @override Widget build(BuildContext context) => Container(color: const Color(0xFF242037), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    YoutubePlayer(controller: controller, aspectRatio: 9 / 16),
    Padding(padding: const EdgeInsets.all(16), child: Text(widget.video.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
    const Text('↑ Swipe for another approved video', style: TextStyle(color: Colors.white70))]));
}

class ColoringPage extends StatefulWidget { const ColoringPage({super.key}); @override State<ColoringPage> createState() => _ColoringPageState(); }
class _ColoringPageState extends State<ColoringPage> {
  final colors = [Colors.pink, Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.brown, Colors.black, Colors.white];
  Color selected = Colors.pink; int picture = 0; bool erasing = false;
  final List<DrawLine> strokes = []; DrawLine? current;
  void addPoint(Offset p) { setState(() { current ??= DrawLine(erasing ? cream : selected, erasing ? 26 : 9); current!.points.add(p); }); }
  void finish() { if (current != null) { strokes.add(current!); current = null; } }
  @override Widget build(BuildContext context) => Column(children: [
    Padding(padding: const EdgeInsets.all(12), child: Row(children: [const Expanded(child: Text('🎨 Magic Coloring', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ink))),
      IconButton(tooltip: 'Undo', onPressed: () => setState(() { finish(); if (strokes.isNotEmpty) strokes.removeLast(); }), icon: const Icon(Icons.undo)),
      IconButton(tooltip: 'Clear', onPressed: () => setState(() { strokes.clear(); current = null; }), icon: const Icon(Icons.delete_outline))])),
    Wrap(spacing: 8, children: List.generate(3, (i) => ChoiceChip(label: Text(['🌸 Flower', '☀️ Sunshine', '🦋 Butterfly'][i]), selected: picture == i, onSelected: (_) => setState(() { picture = i; strokes.clear(); current = null; })))),
    const SizedBox(height: 12),
    Expanded(child: Padding(padding: const EdgeInsets.all(14), child: LayoutBuilder(builder: (context, constraints) => GestureDetector(
      onPanStart: (d) => addPoint(d.localPosition), onPanUpdate: (d) => addPoint(d.localPosition), onPanEnd: (_) => setState(finish),
      child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Container(color: Colors.white, child: CustomPaint(size: Size.infinite, painter: ColoringPainter(picture, [...strokes, if (current != null) current!]))))))),
    SizedBox(height: 58, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
      for (final c in colors) Padding(padding: const EdgeInsets.all(5), child: GestureDetector(onTap: () => setState(() { selected = c; erasing = false; }), child: CircleAvatar(radius: selected == c && !erasing ? 23 : 19, backgroundColor: c, child: selected == c && !erasing ? const Icon(Icons.check, color: Colors.white) : null))),
      IconButton(tooltip: 'Eraser', onPressed: () => setState(() => erasing = true), icon: Icon(Icons.auto_fix_normal, color: erasing ? Colors.deepPurple : ink))])),
    const SizedBox(height: 8),
  ]);
}
class DrawLine { final Color color; final double width; final List<Offset> points = []; DrawLine(this.color, this.width); }
class ColoringPainter extends CustomPainter {
  final int picture; final List<DrawLine> lines; ColoringPainter(this.picture, this.lines);
  @override void paint(Canvas canvas, Size size) {
    final art = Paint()..color = const Color(0xFF5D4A73)..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round;
    canvas.save(); canvas.translate(size.width / 2, size.height / 2); final scale = min(size.width / 320, size.height / 380); canvas.scale(scale);
    if (picture == 0) {
      for (var i = 0; i < 8; i++) { final a = i * pi / 4; canvas.drawOval(Rect.fromCenter(center: Offset(cos(a) * 67, sin(a) * 67 - 38), width: 65, height: 100), art); }
      canvas.drawCircle(const Offset(0, -38), 34, art); canvas.drawLine(const Offset(0, 4), const Offset(0, 160), art);
      canvas.drawOval(const Rect.fromLTWH(-100, 78, 100, 55), art); canvas.drawOval(const Rect.fromLTWH(0, 78, 100, 55), art);
    } else if (picture == 1) {
      canvas.drawCircle(const Offset(0, -35), 83, art);
      for (var i = 0; i < 12; i++) { final a = i * pi / 6; canvas.drawLine(Offset(cos(a) * 102, sin(a) * 102 - 35), Offset(cos(a) * 136, sin(a) * 136 - 35), art); }
      canvas.drawCircle(const Offset(-28, -50), 6, art); canvas.drawCircle(const Offset(28, -50), 6, art);
      canvas.drawArc(const Rect.fromLTWH(-35, -50, 70, 65), 0.2, pi - 0.4, false, art);
    } else {
      for (final s in [-1.0, 1.0]) { canvas.drawOval(Rect.fromCenter(center: Offset(s * 66, -66), width: 120, height: 145), art); canvas.drawOval(Rect.fromCenter(center: Offset(s * 60, 60), width: 115, height: 120), art); }
      canvas.drawOval(const Rect.fromLTWH(-15, -105, 30, 210), art); canvas.drawLine(const Offset(-5, -102), const Offset(-42, -155), art); canvas.drawLine(const Offset(5, -102), const Offset(42, -155), art);
    }
    canvas.restore();
    for (final line in lines) { if (line.points.isEmpty) continue; final p = Paint()..color = line.color..strokeWidth = line.width..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..style = PaintingStyle.stroke; final path = Path()..moveTo(line.points.first.dx, line.points.first.dy); for (final point in line.points.skip(1)) { path.lineTo(point.dx, point.dy); } canvas.drawPath(path, p); if (line.points.length == 1) canvas.drawCircle(line.points.first, line.width / 2, p); }
  }
  @override bool shouldRepaint(covariant ColoringPainter oldDelegate) => true;
}

class Rhyme {
  final String title, en, hi, te;
  const Rhyme(this.title, this.en, this.hi, this.te);
}
const rhymes = [
  Rhyme('🌞 Good Morning', 'Good morning sun, shine so bright! Hello flowers, hello light! Clap your hands and smile today, learn and laugh and sing and play!', 'सूरज आया, रोशनी लाया। फूल खिले, सबको मुस्काया। ताली बजाओ, गाना गाओ। खुशियों से दिन को सजाओ।', 'సూర్యుడు వచ్చాడు, వెలుగు తెచ్చాడు. పూలు నవ్వాయి, రోజు మొదలైంది. చప్పట్లు కొడదాం, పాటలు పాడదాం. ఆనందంగా ఆటలు ఆడదాం.'),
  Rhyme('🐘 Little Elephant', 'Little elephant, step step step. Wiggle your trunk and take a step. Big soft ears, flap flap flap. Time for a gentle happy clap!', 'नन्हा हाथी चलता जाए। अपनी सूँड़ हिलाता जाए। बड़े बड़े कान हिलाए। खुशी खुशी ताली बजाए।', 'చిట్టి ఏనుగు నడుస్తోంది. తొండం ఊపుతూ వస్తోంది. పెద్ద చెవులు ఊపుతోంది. ఆనందంగా ఆడుతోంది.'),
  Rhyme('🌈 Rainbow Colors', 'Red and yellow, green and blue, pretty colors just for you. Purple, orange, pink so bright, rainbow makes the sky delight!', 'लाल पीला हरा नीला। रंगों का संसार रंगीला। बैंगनी नारंगी गुलाबी। इंद्रधनुष है कितना प्यारा!', 'ఎరుపు పసుపు ఆకుపచ్చ నీలం. రంగులతో నిండింది లోకం. ఊదా నారింజ గులాబీ రంగు. ఇంద్రధనుస్సు ఎంతో అందం.'),
];
class RhymesPage extends StatefulWidget { const RhymesPage({super.key}); @override State<RhymesPage> createState() => _RhymesPageState(); }
class _RhymesPageState extends State<RhymesPage> {
  String lang = 'English'; final tts = FlutterTts(); int? speaking;
  @override void dispose() { tts.stop(); super.dispose(); }
  String textFor(Rhyme r) => lang == 'తెలుగు' ? r.te : lang == 'हिन्दी' ? r.hi : r.en;
  Future<void> speak(int i) async { await tts.stop(); if (!mounted) return; await tts.setLanguage(lang == 'తెలుగు' ? 'te-IN' : lang == 'हिन्दी' ? 'hi-IN' : 'en-IN'); await tts.setSpeechRate(0.42); if (!mounted) return; setState(() => speaking = i); await tts.speak(textFor(rhymes[i])); }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('🎵 Sing & Smile', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: ink)),
    const SizedBox(height: 10), SegmentedButton<String>(segments: const [ButtonSegment(value: 'English', label: Text('English')), ButtonSegment(value: 'हिन्दी', label: Text('हिन्दी')), ButtonSegment(value: 'తెలుగు', label: Text('తెలుగు'))], selected: {lang}, onSelectionChanged: (s) async { await tts.stop(); if (!mounted) return; setState(() { lang = s.first; speaking = null; }); }),
    const SizedBox(height: 15),
    for (var i = 0; i < rhymes.length; i++) Card(color: [peach, mint, lavender][i], child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(rhymes[i].title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ink)), const SizedBox(height: 12),
      Text(textFor(rhymes[i]), style: const TextStyle(fontSize: 19, height: 1.6)), const SizedBox(height: 12),
      FilledButton.icon(onPressed: () => speak(i), icon: const Icon(Icons.volume_up), label: Text(speaking == i ? 'Play again' : 'Listen'))]))),
    const Padding(padding: EdgeInsets.all(8), child: Text('Narration uses the voices installed on your device. These are original learning chants, not licensed recordings.')),
  ]);
}

class LearnPage extends StatefulWidget { const LearnPage({super.key}); @override State<LearnPage> createState() => _LearnPageState(); }
class _LearnPageState extends State<LearnPage> {
  int question = 0; String? feedback;
  final questions = const [
    ('Which animal says MOO?', ['🐄 Cow', '🐈 Cat', '🐕 Dog'], 0),
    ('What color is the sun?', ['🟢 Green', '🟡 Yellow', '🔵 Blue'], 1),
    ('How many apples? 🍎🍎🍎', ['One', 'Two', 'Three'], 2),
    ('Which one can fly?', ['🐘 Elephant', '🐦 Bird', '🐢 Turtle'], 1),
  ];
  @override Widget build(BuildContext context) { final q = questions[question % questions.length]; return ListView(padding: const EdgeInsets.all(22), children: [
    const Text('🧩 Tiny Brain Games', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: ink)), const SizedBox(height: 22),
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(24)), child: Text(q.$1, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900), textAlign: TextAlign.center)),
    const SizedBox(height: 20), for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.only(bottom: 12), child: FilledButton.tonal(onPressed: () => setState(() { feedback = i == q.$3 ? '🌟 Wonderful!' : '💛 Try another one!'; if (i == q.$3) { Future.delayed(const Duration(milliseconds: 900), () { if (mounted) setState(() { question++; feedback = null; }); }); } }), style: FilledButton.styleFrom(padding: const EdgeInsets.all(20)), child: Text(q.$2[i], style: const TextStyle(fontSize: 23)))),
    if (feedback != null) Text(feedback!, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
    const SizedBox(height: 25), const Card(color: mint, child: Padding(padding: EdgeInsets.all(18), child: Column(children: [Text('📖 A Tiny Bedtime Story', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('A little rabbit found a thirsty bird. She shared her water. The bird sang a happy song. Sharing makes our world kinder! 🐰🐦', style: TextStyle(fontSize: 18, height: 1.5))]))),
  ]); }
}

Future<bool> adultGate(BuildContext context) async {
  final a = 7 + Random().nextInt(8), b = 6 + Random().nextInt(8);
  final input = TextEditingController();
  final result = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Grown-ups only 🔒'), content: Column(mainAxisSize: MainAxisSize.min, children: [
    Text('What is $a + $b?', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
    TextField(controller: input, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Answer'))]), actions: [
    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
    FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(input.text) == a + b), child: const Text('Continue'))]));
  input.dispose(); return result ?? false;
}
class ParentScreen extends StatefulWidget {
  final List<VideoItem> videos; final int minutes;
  const ParentScreen({required this.videos, required this.minutes, super.key});
  @override State<ParentScreen> createState() => _ParentScreenState();
}
class _ParentScreenState extends State<ParentScreen> {
  late List<VideoItem> items; late int minutes;
  final idController = TextEditingController(), titleController = TextEditingController();
  @override void initState() { super.initState(); items = [...widget.videos]; minutes = widget.minutes; }
  @override void dispose() { idController.dispose(); titleController.dispose(); super.dispose(); }
  String? extractId(String raw) {
    final s = raw.trim(); if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(s)) return s;
    final u = Uri.tryParse(s); if (u == null || !(u.scheme == 'https' || u.scheme == 'http')) return null;
    final host = u.host.toLowerCase();
    if (host == 'youtu.be' || host == 'www.youtu.be') { final id = u.pathSegments.isEmpty ? '' : u.pathSegments.first; return RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id) ? id : null; }
    if (host == 'youtube.com' || host == 'www.youtube.com' || host == 'm.youtube.com') {
      final id = u.queryParameters['v'] ?? (u.pathSegments.length >= 2 && ['shorts','embed'].contains(u.pathSegments.first) ? u.pathSegments[1] : '');
      return RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id) ? id : null;
    }
    return null;
  }
  Future<void> save() async { final p = await SharedPreferences.getInstance(); await p.setStringList('approvedVideos', items.map((e) => e.packed).toList()); await p.setInt('minutes', minutes); if (mounted) Navigator.pop(context); }
  void add() { final id = extractId(idController.text); if (id == null || titleController.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid YouTube link or ID and a title.'))); return; }
    if (items.any((v) => v.id == id)) return;
    setState(() => items.add(VideoItem(id, titleController.text.trim()))); idController.clear(); titleController.clear(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('🔒 Parent controls')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Approve videos one by one', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const Text('Preview each video yourself before approving. Embedded YouTube may still show its own ads, links, or suggested content; this is not a fully isolated video environment.'),
    const SizedBox(height: 12), TextField(controller: idController, decoration: const InputDecoration(labelText: 'YouTube video URL or ID', border: OutlineInputBorder())),
    const SizedBox(height: 10), TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Friendly video title', border: OutlineInputBorder())),
    const SizedBox(height: 10), FilledButton.icon(onPressed: add, icon: const Icon(Icons.add), label: const Text('Add approved video')),
    for (var i = 0; i < items.length; i++) ListTile(title: Text(items[i].title), subtitle: Text(items[i].id), trailing: IconButton(onPressed: () => setState(() => items.removeAt(i)), icon: const Icon(Icons.delete_outline))),
    const Divider(height: 32), Text('Screen time: $minutes minutes', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    Slider(value: minutes.toDouble(), min: 5, max: 60, divisions: 11, label: '$minutes min', onChanged: (v) => setState(() => minutes = v.round())),
    const Text('Screen-time limits apply while the app is running; this is a gentle reminder, not an operating-system-level restriction.'),
    const SizedBox(height: 25), FilledButton(onPressed: save, child: const Text('Save parent settings')),
  ]));
}
