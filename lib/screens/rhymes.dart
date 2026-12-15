import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../content.dart';
import '../main.dart' show jashuInk, jashuLavender, jashuMint, jashuPeach, jashuPurple;

class RhymesScreen extends StatefulWidget {
  const RhymesScreen({super.key});
  @override
  State<RhymesScreen> createState() => _RhymesScreenState();
}

class _RhymesScreenState extends State<RhymesScreen> {
  final tts = FlutterTts();
  String language = 'en-IN';
  int expanded = -1;
  String search = '';
  int? speaking;

  Future<void> play(int index) async {
    try {
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(0.43);
      if (!mounted) return;
      setState(() => speaking = index);
      await tts.speak(nurseryRhymes[index].textFor(language));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voice unavailable. Please install the selected language voice in Android text-to-speech settings.')));
    }
  }

  @override
  void dispose() { tts.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(17),
    children: [
      const Text('Sing, Smile & Learn', style: TextStyle(fontSize: 27,
        color: jashuInk, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text('${nurseryRhymes.length} original little rhymes. Pick a language and listen!'),
      const SizedBox(height: 15),
      Wrap(spacing: 8, children: [
        for (final lang in const <String, String>{
          'en-IN': 'English', 'te-IN': 'Telugu', 'hi-IN': 'Hindi',
        }.entries)
          ChoiceChip(label: Text(lang.value), selected: language == lang.key,
            onSelected: (_) async {
              await tts.stop();
              if (mounted) setState(() { language = lang.key; speaking = null; });
            }),
      ]),
      const SizedBox(height: 10),
      TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search),
        labelText: 'Find a rhyme', border: OutlineInputBorder()),
        onChanged: (value) => setState(() => search = value.trim().toLowerCase())),
      const SizedBox(height: 10),
      for (var i = 0; i < nurseryRhymes.length; i++)
        if (nurseryRhymes[i].title.toLowerCase().contains(search))
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Card(
          color: [jashuLavender, jashuMint, jashuPeach][i % 3],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: InkWell(borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => expanded = expanded == i ? -1 : i),
            child: Padding(padding: const EdgeInsets.all(17), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(nurseryRhymes[i].emoji, style: const TextStyle(fontSize: 31)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(nurseryRhymes[i].title, style:
                    const TextStyle(fontSize: 18, color: jashuInk,
                      fontWeight: FontWeight.w900))),
                  Icon(expanded == i ? Icons.expand_less : Icons.expand_more),
                ]),
                if (expanded == i) ...[
                  const SizedBox(height: 12),
                  Text(nurseryRhymes[i].textFor(language),
                    style: const TextStyle(fontSize: 18, height: 1.6)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    FilledButton.icon(onPressed: () => play(i),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: Text(speaking == i ? 'Listen again' : 'Listen')),
                    OutlinedButton.icon(onPressed: () async {
                      await tts.stop();
                      if (mounted) setState(() => speaking = null);
                    }, icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Stop')),
                  ]),
                ],
              ])),
          ),
        )),
      const Padding(padding: EdgeInsets.all(10), child: Text(
        'Speech comes from the text-to-speech voices on your device. These chants are original, not recordings of commercial songs. Telugu and Hindi voices may require installation.',
        style: TextStyle(fontSize: 13, color: jashuPurple))),
    ],
  );
}
