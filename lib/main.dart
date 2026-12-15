import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';
import 'theme/jashu_colors.dart';
import 'screens/coloring.dart';
import 'screens/learning.dart';
import 'screens/parents.dart';
import 'screens/rhymes.dart';
import 'screens/stories.dart';
import 'screens/videos.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JashuApp());
}


class JashuApp extends StatelessWidget {
  const JashuApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "Jashu's Little World",
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: jashuCream,
      colorScheme: ColorScheme.fromSeed(seedColor: jashuPurple),
      appBarTheme: const AppBarTheme(backgroundColor: jashuCream,
        foregroundColor: jashuInk, centerTitle: false),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: jashuInk),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, color: jashuInk),
        bodyLarge: TextStyle(color: jashuInk),
      ),
    ),
    home: const HomeShell(),
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedTab = 0;
  AppLibrary library = AppLibrary();
  bool loading = true;
  bool breakTime = false;
  DateTime started = DateTime.now();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _load();
    timer = Timer.periodic(const Duration(seconds: 15), (_) => _checkTimer());
  }

  Future<void> _load() async {
    final loaded = await AppLibrary.load();
    if (!mounted) return;
    setState(() { library = loaded; loading = false; });
  }

  void _checkTimer() {
    if (!mounted || loading || breakTime) return;
    if (DateTime.now().difference(started).inMinutes >= library.screenMinutes) {
      setState(() => breakTime = true);
    }
  }

  Future<void> _parents() async {
    final allowed = await askAdult(context);
    if (!allowed || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ParentSettingsScreen(initialLibrary: library),
    ));
    if (!mounted) return;
    await _load();
    if (mounted) setState(() { started = DateTime.now(); breakTime = false; });
  }

  void _chooseTab(int tab) => setState(() => selectedTab = tab);

  void _openPage(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      JashuHome(onSelect: _chooseTab, onOpen: _openPage),
      VideosScreen(videos: library.videos, channels: library.channels),
      const ColoringScreen(),
      const RhymesScreen(),
      const ExploreScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Jashu's Little World", style: TextStyle(fontSize: 19,
            fontWeight: FontWeight.w900, color: jashuInk)),
          Text('A tiny world of big discoveries',
            style: TextStyle(fontSize: 11, color: jashuPurple)),
        ]),
        leading: const Padding(padding: EdgeInsets.all(9),
          child: CircleAvatar(backgroundColor: jashuLavender,
            child: Icon(Icons.auto_awesome, color: jashuPurple))),
        actions: [IconButton(
          tooltip: 'Parent settings',
          onPressed: _parents,
          icon: const Icon(Icons.admin_panel_settings_rounded),
        )],
      ),
      body: SafeArea(child: loading
        ? const Center(child: CircularProgressIndicator())
        : breakTime ? _BreakTime(onParent: _parents)
        : screens[selectedTab]),
      bottomNavigationBar: loading || breakTime ? null : NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: _chooseTab,
        height: 76,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.smart_display_rounded), label: 'Videos'),
          NavigationDestination(icon: Icon(Icons.palette_rounded), label: 'Color'),
          NavigationDestination(icon: Icon(Icons.music_note_rounded), label: 'Rhymes'),
          NavigationDestination(icon: Icon(Icons.extension_rounded), label: 'Explore'),
        ],
      ),
    );
  }
}

class JashuHome extends StatelessWidget {
  final ValueChanged<int> onSelect;
  final ValueChanged<Widget> onOpen;
  const JashuHome({required this.onSelect, required this.onOpen, super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [jashuLavender, jashuPink]),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('HELLO, LITTLE STAR!',
            style: TextStyle(letterSpacing: 1.2, color: jashuPurple,
              fontWeight: FontWeight.w800, fontSize: 12)),
          SizedBox(height: 8),
          Text('Ready to learn and play?', style: TextStyle(
            fontSize: 28, fontWeight: FontWeight.w900, color: jashuInk)),
          SizedBox(height: 10),
          Text('Made for curious little minds, ages 3 to 5.',
            style: TextStyle(fontSize: 15, color: jashuInk)),
          SizedBox(height: 15),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Icon(Icons.emoji_nature, size: 39, color: Colors.deepOrange),
            Icon(Icons.cloud, size: 40, color: Colors.blueAccent),
            Icon(Icons.favorite_rounded, size: 40, color: Colors.pinkAccent),
            Icon(Icons.sunny, size: 40, color: Colors.amber),
          ]),
        ]),
      ),
      const SizedBox(height: 22),
      const Text('Choose an adventure', style: TextStyle(fontSize: 24,
        fontWeight: FontWeight.w900, color: jashuInk)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: FeatureCard(title: 'Little Reels', subtitle: 'Videos in the app',
          icon: Icons.smart_display_rounded, color: jashuPeach,
          onTap: () => onSelect(1))),
        const SizedBox(width: 12),
        Expanded(child: FeatureCard(title: 'Magic Colors', subtitle: '9 picture books',
          icon: Icons.palette_rounded, color: jashuMint,
          onTap: () => onSelect(2))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: FeatureCard(title: 'Nursery Rhymes', subtitle: '12 songs, 3 languages',
          icon: Icons.music_note_rounded, color: jashuLavender,
          onTap: () => onSelect(3))),
        const SizedBox(width: 12),
        Expanded(child: FeatureCard(title: 'Play & Learn', subtitle: '40 little questions',
          icon: Icons.extension_rounded, color: const Color(0xFFFFF2C5),
          onTap: () => onOpen(const LearningScreen()))),
      ]),
      const SizedBox(height: 12),
      FeatureCard(title: 'Bedtime Stories', subtitle: '10 original stories to read or hear',
        icon: Icons.auto_stories_rounded, color: const Color(0xFFDDEBFF),
        horizontal: true, onTap: () => onOpen(const StoriesScreen())),
      const SizedBox(height: 22),
      const Text('Little moments, lovely memories.', textAlign: TextAlign.center,
        style: TextStyle(color: jashuPurple)),
    ],
  );
}

class FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool horizontal;
  final VoidCallback onTap;
  const FeatureCard({required this.title, required this.subtitle,
    required this.icon, required this.color, required this.onTap,
    this.horizontal = false, super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(23),
    child: InkWell(
      borderRadius: BorderRadius.circular(23),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: horizontal
          ? Row(children: [
              Icon(icon, size: 48, color: jashuPurple),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(title, style: const TextStyle(fontSize: 19,
                  fontWeight: FontWeight.w900)),
                  Text(subtitle, style: const TextStyle(fontSize: 13))])),
              const Icon(Icons.chevron_right_rounded),
            ])
          : SizedBox(height: 139,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(icon, size: 41, color: jashuPurple),
                const Spacer(),
                Text(title, style: const TextStyle(fontSize: 17,
                  fontWeight: FontWeight.w900)),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ])),
      ),
    ),
  );
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Explore & imagine', style: TextStyle(fontSize: 27,
      fontWeight: FontWeight.w900, color: jashuInk)),
    const SizedBox(height: 8),
    const Text('Choose a game or a gentle bedtime story.'),
    const SizedBox(height: 18),
    FeatureCard(title: 'Play & Learn', subtitle: 'Animals, numbers, fruits, colors, shapes and habits',
      icon: Icons.extension_rounded, color: jashuMint, horizontal: true,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const LearningScreen()))),
    const SizedBox(height: 12),
    FeatureCard(title: 'Bedtime Stories', subtitle: 'Read aloud in English, Telugu and Hindi',
      icon: Icons.auto_stories_rounded, color: jashuLavender, horizontal: true,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const StoriesScreen()))),
    const SizedBox(height: 18),
    const Card(color: jashuPeach, child: Padding(
      padding: EdgeInsets.all(18), child: Text(
        'Tip for grown-ups: Read a story together, then ask your child what the characters learned.',
        style: TextStyle(fontSize: 16, height: 1.5)))),
  ]);
}

class _BreakTime extends StatelessWidget {
  final VoidCallback onParent;
  const _BreakTime({required this.onParent});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(padding: const EdgeInsets.all(30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.nights_stay_rounded, color: jashuPurple, size: 90),
        const SizedBox(height: 16),
        const Text('Time for a little break!', style: TextStyle(fontSize: 27,
          fontWeight: FontWeight.w900), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        const Text('Stretch, rest your eyes and play away from the screen.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: onParent,
          icon: const Icon(Icons.lock_open_rounded),
          label: const Text('Ask a grown-up')),
      ])),
  );
}

Future<bool> askAdult(BuildContext context) async {
  final random = Random.secure();
  final a = 7 + random.nextInt(8);
  final b = 7 + random.nextInt(8);
  final controller = TextEditingController();
  final value = await showDialog<bool>(context: context, builder: (dialogContext) =>
    AlertDialog(
      title: const Text('Grown-ups only'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Please solve this question to open Parent Settings.'),
        const SizedBox(height: 14),
        Text('$a + $b = ?', style: const TextStyle(fontSize: 27,
          fontWeight: FontWeight.w900)),
        TextField(controller: controller, autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Answer')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.of(dialogContext)
          .pop(int.tryParse(controller.text.trim()) == a + b),
          child: const Text('Continue')),
      ],
    ));
  controller.dispose();
  return value ?? false;
}
