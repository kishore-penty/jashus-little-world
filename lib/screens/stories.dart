import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../content.dart';
import '../main.dart' show jashuInk, jashuLavender, jashuMint, jashuPurple;

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});
  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  final tts = FlutterTts();
  String language = 'en-IN';
  int? selected;

  Future<void> readStory() async {
    if (selected == null) return;
    try {
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(0.39);
      await tts.speak(bedtimeStories[selected!].textFor(language));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not start voice narration. Check your text-to-speech language pack.')));
    }
  }

  @override
  void dispose() { tts.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bedtime Stories')),
    body: selected == null ? ListView(padding: const EdgeInsets.all(17), children: [
      const Text('A little story before sleep',
        style: TextStyle(fontSize: 25, color: jashuInk,
          fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text('${bedtimeStories.length} gentle stories about kindness, nature and friendship.'),
      const SizedBox(height: 18),
      for (var i = 0; i < bedtimeStories.length; i++)
        Card(color: i.isEven ? jashuLavender : jashuMint,
          child: ListTile(contentPadding: const EdgeInsets.all(13),
            leading: Text(bedtimeStories[i].emoji,
              style: const TextStyle(fontSize: 33)),
            title: Text(bedtimeStories[i].title,
              style: const TextStyle(fontWeight: FontWeight.w800,
                fontSize: 17)),
            subtitle: const Text('Tap to read or listen'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => setState(() => selected = i))),
    ]) : ListView(padding: const EdgeInsets.all(22), children: [
      TextButton.icon(onPressed: () async {
        await tts.stop();
        if (mounted) setState(() => selected = null);
      }, icon: const Icon(Icons.arrow_back), label: const Text('All stories')),
      const SizedBox(height: 10),
      Center(child: Text(bedtimeStories[selected!].emoji,
        style: const TextStyle(fontSize: 95))),
      const SizedBox(height: 12),
      Text(bedtimeStories[selected!].title, textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 25, color: jashuInk,
          fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.center, spacing: 7, children: [
        for (final lang in const <String, String>{
          'en-IN': 'English', 'te-IN': 'Telugu', 'hi-IN': 'Hindi',
        }.entries)
          ChoiceChip(label: Text(lang.value), selected: language == lang.key,
            onSelected: (_) async {
              await tts.stop();
              if (mounted) setState(() => language = lang.key);
            }),
      ]),
      const SizedBox(height: 18),
      Card(color: jashuLavender, child: Padding(padding: const EdgeInsets.all(22),
        child: Text(bedtimeStories[selected!].textFor(language),
          style: const TextStyle(fontSize: 20, height: 1.7, color: jashuInk)))),
      const SizedBox(height: 18),
      FilledButton.icon(onPressed: readStory, icon: const Icon(Icons.volume_up),
        label: const Text('Read aloud')),
      OutlinedButton.icon(onPressed: tts.stop, icon: const Icon(Icons.stop),
        label: const Text('Stop narration')),
      const SizedBox(height: 15),
      const Text('Quiet question: What kind thing did the characters do?',
        style: TextStyle(fontSize: 16, color: jashuPurple),
        textAlign: TextAlign.center),
    ]),
  );
}
