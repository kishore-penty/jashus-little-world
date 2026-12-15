
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  final FlutterTts tts = FlutterTts();

  final List<Map<String, String>> stories = [
    {
      'title': 'The Kind Little Rabbit',
      'text': 'Once upon a time, a little rabbit found '
          'a basket of carrots. She shared them with '
          'her friends. Everyone was happy. '
          'The rabbit learned that sharing brings joy.'
    },
    {
      'title': 'The Helpful Elephant',
      'text': 'A baby elephant saw a bird struggling '
          'to reach its nest. The elephant gently '
          'lifted the bird with its trunk. '
          'The bird thanked its kind friend.'
    },
    {
      'title': 'The Brave Little Ant',
      'text': 'A tiny ant wanted to cross a small stream. '
          'She found a leaf and used it as a boat. '
          'Slowly she reached the other side. '
          'She learned that small ideas can solve big problems.'
    },
    {
      'title': 'The Friendly Moon',
      'text': 'Every night, the moon watched over '
          'the sleepy forest. The stars twinkled '
          'and the animals rested peacefully. '
          'The moon whispered good night to everyone.'
    },
    {
      'title': 'The Honest Little Boy',
      'text': 'A boy found a beautiful toy in the park. '
          'He returned it to its owner. '
          'Everyone appreciated his honesty. '
          'He felt proud of doing the right thing.'
    },
    {
      'title': 'The Happy Butterfly',
      'text': 'A colorful butterfly visited flowers '
          'every morning. She helped spread pollen '
          'from flower to flower. '
          'The garden became full of beautiful blossoms.'
    },
    {
      'title': 'The Clever Fox',
      'text': 'A fox found a narrow bridge across a river. '
          'Instead of rushing, she crossed carefully. '
          'She reached home safely and learned '
          'that patience is important.'
    },
    {
      'title': 'The Little Star',
      'text': 'A little star felt too small to shine. '
          'One night, a lost bird followed its light home. '
          'The star realized even a tiny light can help.'
    },
    {
      'title': 'The Sharing Monkey',
      'text': 'A monkey collected sweet bananas. '
          'He saw his hungry friends and shared them. '
          'They enjoyed a happy picnic together.'
    },
    {
      'title': 'The Rainbow Garden',
      'text': 'After a rainy morning, a rainbow '
          'appeared above a garden. '
          'The flowers looked up and smiled. '
          'Every color made the world more beautiful.'
    },
  ];

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  Future<void> readStory(String story) async {
    await tts.stop();
    await tts.setLanguage('en-IN');
    await tts.setSpeechRate(0.4);
    await tts.speak(story);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌙 Bedtime Stories'),
        backgroundColor: const Color(0xFFD8E8FF),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: stories.length,
        itemBuilder: (context, index) {
          final story = stories[index];

          return Card(
            child: ListTile(
              leading: const Text(
                '📖',
                style: TextStyle(fontSize: 30),
              ),
              title: Text(
                story['title']!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(
                        title: Text(story['title']!),
                      ),
                      body: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Text(
                            story['title']!,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            story['text']!,
                            style: const TextStyle(
                              fontSize: 21,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 25),
                          FilledButton.icon(
                            onPressed: () =>
                                readStory(story['text']!),
                            icon: const Icon(Icons.volume_up),
                            label: const Text('Read Aloud'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => tts.stop(),
                            icon: const Icon(Icons.stop),
                            label: const Text('Stop'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
