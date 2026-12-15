
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class RhymesScreen extends StatefulWidget {
  const RhymesScreen({super.key});

  @override
  State<RhymesScreen> createState() => _RhymesScreenState();
}

class _RhymesScreenState extends State<RhymesScreen> {
  final FlutterTts tts = FlutterTts();
  String selectedLanguage = 'All';

  final List<Map<String, String>> rhymes = [
    {
      'title': 'Little Star',
      'language': 'English',
      'code': 'en-US',
      'text': 'Little star, shining bright, '
          'sparkle softly through the night. '
          'One, two, three, come play with me!'
    },
    {
      'title': 'Happy Butterfly',
      'language': 'English',
      'code': 'en-US',
      'text': 'Butterfly, butterfly, fly so high, '
          'paint your colors across the sky. '
          'Rest on flowers, dance with me, '
          'happy as a butterfly can be.'
    },
    {
      'title': 'Counting Fun',
      'language': 'English',
      'code': 'en-US',
      'text': 'One little sun, two little shoes, '
          'three little birds singing the blues. '
          'Four bright flowers, five green trees, '
          'count them all with me, please!'
    },
    {
      'title': 'చిట్టి పాప',
      'language': 'Telugu',
      'code': 'te-IN',
      'text': 'చిట్టి పాప నవ్వు చూడు. '
          'చిన్ని చిన్ని అడుగులు వేయి. '
          'ఆడుతూ పాడుతూ నేర్చుకుందాం.'
    },
    {
      'title': 'చందమామ',
      'language': 'Telugu',
      'code': 'te-IN',
      'text': 'చందమామ రా రా, '
          'చిన్నారితో ఆడరా. '
          'వెన్నెల వెలుగులో '
          'మంచి కథ చెప్పరా.'
    },
    {
      'title': 'రంగుల పాట',
      'language': 'Telugu',
      'code': 'te-IN',
      'text': 'ఎరుపు పువ్వు అందంగా, '
          'పసుపు సూర్యుడు వెలుగుగా. '
          'ఆకుపచ్చ చెట్లు చూద్దాం, '
          'రంగులన్నీ నేర్చుకుందాం.'
    },
    {
      'title': 'प्यारी चिड़िया',
      'language': 'Hindi',
      'code': 'hi-IN',
      'text': 'प्यारी चिड़िया गाना गाए, '
          'सुबह सुबह खुशियाँ लाए। '
          'आओ मिलकर खेलें हम।'
    },
    {
      'title': 'रंग बिरंगे फूल',
      'language': 'Hindi',
      'code': 'hi-IN',
      'text': 'लाल फूल और पीला फूल, '
          'रंग सीखना कितना कूल। '
          'नीला आसमान, हरी घास, '
          'खुशियाँ रहतीं अपने पास।'
    },
    {
      'title': 'एक दो तीन',
      'language': 'Hindi',
      'code': 'hi-IN',
      'text': 'एक दो तीन, गिनती सीखें, '
          'चार पाँच छह, आगे देखें। '
          'सात आठ नौ और दस, '
          'खेलें मिलकर हम सब बस।'
    },
  ];

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  Future<void> playRhyme(Map<String, String> rhyme) async {
    await tts.stop();
    await tts.setLanguage(rhyme['code']!);
    await tts.setSpeechRate(0.42);
    await tts.speak(rhyme['text']!);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = selectedLanguage == 'All'
        ? rhymes
        : rhymes
            .where((r) => r['language'] == selectedLanguage)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎵 Nursery Rhymes'),
        backgroundColor: const Color(0xFFE3D7FF),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: ['All', 'English', 'Telugu', 'Hindi']
                  .map(
                    (language) => ChoiceChip(
                      label: Text(language),
                      selected: selectedLanguage == language,
                      onSelected: (_) {
                        setState(() {
                          selectedLanguage = language;
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final rhyme = filtered[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rhyme['title']!,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          rhyme['text']!,
                          style: const TextStyle(fontSize: 17),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => playRhyme(rhyme),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play Rhyme'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          TextButton.icon(
            onPressed: () => tts.stop(),
            icon: const Icon(Icons.stop),
            label: const Text('Stop Audio'),
          ),
        ],
      ),
    );
  }
}
