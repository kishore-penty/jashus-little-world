
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JashuApp());
}

const pink = Color(0xFFFFD9E8);
const purple = Color(0xFF7755BD);
const cream = Color(0xFFFFF9F1);

class JashuApp extends StatelessWidget {
  const JashuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Jashu's Little World",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: pink,
        title: const Text("🌈 Jashu's Little World"),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              "Hello, little superstar! ⭐",
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: purple,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Let's watch, color, sing and learn!",
              style: TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 24),
            _tile(context, "🎬", "Jashu Videos",
                "Parent-approved videos", const VideoScreen(),
                const Color(0xFFFFE0D0)),
            _tile(context, "🎨", "Magic Coloring",
                "Draw with your fingers", const ColoringScreen(),
                const Color(0xFFFFE8A9)),
            _tile(context, "🎵", "Nursery Rhymes",
                "English • Telugu • Hindi", const RhymesScreen(),
                const Color(0xFFE3D7FF)),
            _tile(context, "🧩", "Play & Learn",
                "Fun animal quiz", const LearningScreen(),
                const Color(0xFFD9F4D5)),
            _tile(context, "🌙", "Bedtime Story",
                "A sweet little story", const StoryScreen(),
                const Color(0xFFD8E8FF)),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    String emoji,
    String title,
    String subtitle,
    Widget page,
    Color color,
  ) {
    return Card(
      color: color,
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: Text(emoji, style: const TextStyle(fontSize: 35)),
        title: Text(title,
            style: const TextStyle(
                fontSize: 19, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    );
  }
}

class ColoringScreen extends StatefulWidget {
  const ColoringScreen({super.key});

  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  final List<Offset?> points = [];
  Color selectedColor = Colors.pink;
  final colors = [
    Colors.pink, Colors.red, Colors.orange,
    Colors.yellow, Colors.green, Colors.blue,
    Colors.purple, Colors.black,
  ];
  final List<Color> pointColors = [];

  void addPoint(Offset? point) {
    setState(() {
      points.add(point);
      pointColors.add(selectedColor);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🎨 Magic Coloring")),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text("Draw something beautiful! 🌈",
                style: TextStyle(fontSize: 20)),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: purple, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (d) => addPoint(d.localPosition),
                      onPanUpdate: (d) => addPoint(d.localPosition),
                      onPanEnd: (_) => addPoint(null),
                      child: CustomPaint(
                        painter: DrawingPainter(points, pointColors),
                        child: const SizedBox.expand(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 10,
            children: colors.map((color) {
              return GestureDetector(
                onTap: () => setState(() => selectedColor = color),
                child: Container(
                  width: 38,
                  height: 38,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selectedColor == color
                          ? Colors.black
                          : Colors.white,
                      width: 3,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          TextButton.icon(
            onPressed: () => setState(() {
              points.clear();
              pointColors.clear();
            }),
            icon: const Icon(Icons.delete_outline),
            label: const Text("Clear Drawing"),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<Offset?> points;
  final List<Color> colors;

  DrawingPainter(this.points, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length; i++) {
      if (points[i] == null) continue;
      final paint = Paint()
        ..color = colors[i]
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round;

      if (i + 1 < points.length && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      } else {
        canvas.drawCircle(points[i]!, 3.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) => true;
}

class RhymesScreen extends StatefulWidget {
  const RhymesScreen({super.key});

  @override
  State<RhymesScreen> createState() => _RhymesScreenState();
}

class _RhymesScreenState extends State<RhymesScreen> {
  final FlutterTts tts = FlutterTts();

  final rhymes = [
    {
      'title': 'English — Little Star',
      'language': 'en-US',
      'text': 'Little star, shine so bright. '
          'Smile and sparkle through the night. '
          'One, two, three, come play with me!'
    },
    {
      'title': 'తెలుగు — చిట్టి పాప',
      'language': 'te-IN',
      'text': 'చిట్టి పాప నవ్వు చూడు. '
          'చిన్ని చిన్ని అడుగులు వేయి. '
          'ఆడుతూ పాడుతూ నేర్చుకుందాం.'
    },
    {
      'title': 'हिन्दी — प्यारी चिड़िया',
      'language': 'hi-IN',
      'text': 'प्यारी चिड़िया गाना गाए। '
          'सुबह सुबह खुशियाँ लाए। '
          'आओ मिलकर खेलें हम।'
    },
  ];

  Future<void> speak(Map<String, String> rhyme) async {
    await tts.stop();
    await tts.setLanguage(rhyme['language']!);
    await tts.setSpeechRate(0.42);
    await tts.speak(rhyme['text']!);
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🎵 Nursery Rhymes")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Tap Play to listen to a rhyme!",
            style: TextStyle(fontSize: 19),
          ),
          const SizedBox(height: 16),
          ...rhymes.map((rhyme) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rhyme['title']!,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(rhyme['text']!,
                      style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => speak(rhyme),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text("Play"),
                  ),
                ],
              ),
            ),
          )),
          OutlinedButton.icon(
            onPressed: () => tts.stop(),
            icon: const Icon(Icons.stop),
            label: const Text("Stop"),
          ),
        ],
      ),
    );
  }
}

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  int question = 0;
  String message = "Choose the correct animal!";

  final questions = [
    {
      'question': 'Which animal says MEOW?',
      'answer': '🐱',
      'options': ['🐶', '🐱', '🐘'],
    },
    {
      'question': 'Which animal is very big?',
      'answer': '🐘',
      'options': ['🐜', '🐘', '🐱'],
    },
    {
      'question': 'Which animal says WOOF?',
      'answer': '🐶',
      'options': ['🐶', '🐰', '🐸'],
    },
  ];

  void choose(String answer) {
    final correct = answer == questions[question]['answer'];
    setState(() {
      message = correct ? "Wonderful! ⭐" : "Try again! 💕";
      if (correct) question = (question + 1) % questions.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = questions[question];
    final options = item['options'] as List<String>;

    return Scaffold(
      appBar: AppBar(title: const Text("🧩 Play & Learn")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item['question'] as String,
                style: const TextStyle(fontSize: 23)),
            const SizedBox(height: 25),
            Wrap(
              alignment: WrapAlignment.center,
              children: options.map((animal) => Padding(
                padding: const EdgeInsets.all(8),
                child: ElevatedButton(
                  onPressed: () => choose(animal),
                  child: Text(animal,
                      style: const TextStyle(fontSize: 45)),
                ),
              )).toList(),
            ),
            const SizedBox(height: 20),
            Text(message, style: const TextStyle(fontSize: 21)),
          ],
        ),
      ),
    );
  }
}

class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🌙 Bedtime Story")),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("🐰 The Kind Little Rabbit",
                style: TextStyle(
                    fontSize: 25, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            Text(
              "Once upon a time, a little rabbit found a basket "
              "of sweet carrots.\n\n"
              "Instead of eating them all, she shared them "
              "with her forest friends.\n\n"
              "Everyone smiled and thanked her.\n\n"
              "That night, the rabbit learned something special: "
              "sharing makes happiness grow. 🌟",
              style: TextStyle(fontSize: 21, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final List<String> videos = [];
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadVideos();
  }

  Future<void> loadVideos() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      videos.addAll(prefs.getStringList('approvedVideos') ?? []);
    });
  }

  Future<void> addVideo() async {
    final url = controller.text.trim();
    final uri = Uri.tryParse(url);
    final allowed = uri != null &&
        uri.scheme == 'https' &&
        (uri.host == 'youtube.com' ||
         uri.host == 'www.youtube.com' ||
         uri.host == 'youtu.be' ||
         uri.host == 'm.youtube.com');

    if (!allowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid YouTube URL")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    setState(() {
      videos.add(url);
      controller.clear();
    });
    await prefs.setStringList('approvedVideos', videos);
  }

  Future<void> openVideo(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to open video")),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🎬 Jashu Videos")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Parents: Add approved YouTube video links.",
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: "YouTube URL",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: addVideo,
            child: const Text("Add Approved Video"),
          ),
          const SizedBox(height: 20),
          if (videos.isEmpty)
            const Text("No videos added yet."),
          ...videos.map((url) => Card(
            child: ListTile(
              leading: const Icon(Icons.play_circle_fill,
                  color: purple, size: 36),
              title: const Text("Watch approved video"),
              subtitle: Text(url, maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              onTap: () => openVideo(url),
            ),
          )),
        ],
      ),
    );
  }
}
