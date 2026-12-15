import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:jashus_little_world/theme/jashu_colors.dart';
import '../content.dart';
import '../main.dart' show jashuInk, jashuLavender, jashuMint, jashuPeach, jashuPurple;

class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Play & Learn')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Little brain adventures', style: TextStyle(fontSize: 26,
        fontWeight: FontWeight.w900, color: jashuInk)),
      const SizedBox(height: 6),
      const Text('Pick a game. Every correct answer earns a happy star!'),
      const SizedBox(height: 18),
      for (final entry in quizCategories.entries)
        Card(color: entry.key.length.isEven ? jashuLavender : jashuMint,
          child: ListTile(contentPadding: const EdgeInsets.all(15),
            leading: const Icon(Icons.extension_rounded, size: 33, color: jashuPurple),
            title: Text(entry.key, style: const TextStyle(fontSize: 18,
              fontWeight: FontWeight.w900)),
            subtitle: Text('${entry.value.length} fun questions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => QuizScreen(topic: entry.key,
                questions: entry.value))),
          )),
      const SizedBox(height: 12),
      Card(color: jashuPeach, child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: const Icon(Icons.grid_view_rounded, size: 33, color: jashuPurple),
        title: const Text('Memory Match', style: TextStyle(fontSize: 18,
          fontWeight: FontWeight.w900)),
        subtitle: const Text('Find two matching animal pictures'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const MemoryMatchScreen())),
      )),
      const SizedBox(height: 10),
      const Text('Picture flashcards', style: TextStyle(fontSize: 21,
        fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      for (final entry in flashcardSets.entries)
        Card(child: ListTile(
          leading: const Icon(Icons.style_rounded, color: jashuPurple),
          title: Text(entry.key),
          subtitle: Text('${entry.value.length} learning cards'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => FlashcardScreen(title: entry.key, cards: entry.value))),
        )),
    ]),
  );
}

class QuizScreen extends StatefulWidget {
  final String topic;
  final List<QuizQuestion> questions;
  const QuizScreen({required this.topic, required this.questions, super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int questionIndex = 0;
  int? selected;
  int earnedStars = 0;
  final tts = FlutterTts();

  void answer(int choice) {
    if (selected != null) return;
    setState(() {
      selected = choice;
      if (choice == widget.questions[questionIndex].correctIndex) earnedStars++;
    });
  }

  void next() => setState(() {
    selected = null;
    questionIndex = (questionIndex + 1) % widget.questions.length;
  });

  @override
  void dispose() { tts.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[questionIndex];
    final correct = selected == question.correctIndex;
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic)),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Question ${questionIndex + 1} / ${widget.questions.length}',
            style: const TextStyle(color: jashuPurple)),
          Text('$earnedStars stars', style: const TextStyle(
            color: jashuPurple, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 17),
        Container(padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(color: jashuLavender,
            borderRadius: BorderRadius.circular(25)),
          child: Column(children: [
            const Icon(Icons.lightbulb_rounded, size: 48, color: jashuPurple),
            const SizedBox(height: 12),
            Text(question.question, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, color: jashuInk,
                fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            TextButton.icon(onPressed: () async {
              await tts.setLanguage('en-IN');
              await tts.setSpeechRate(0.42);
              await tts.speak(question.question);
            }, icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Read question')),
          ])),
        const SizedBox(height: 20),
        for (var index = 0; index < question.choices.length; index++)
          Padding(padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(height: 76, child: FilledButton.tonal(
              onPressed: selected == null ? () => answer(index) : null,
              style: FilledButton.styleFrom(backgroundColor:
                selected == index ? (correct ? jashuMint : jashuPeach) : Colors.white),
              child: Text(question.choices[index], style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold)),
            ))),
        if (selected != null) ...[
          const SizedBox(height: 10),
          Text(correct ? 'Wonderful! You earned a star!' : 'Great try! Let us learn together.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          if (!correct) Padding(padding: const EdgeInsets.all(10),
            child: Text('Answer: ${question.choices[question.correctIndex]}',
              textAlign: TextAlign.center)),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: next, icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Next question')),
        ],
      ])),
    );
  }
}

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});
  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  late List<String> cards;
  final Set<int> matched = {};
  final List<int> revealed = [];
  bool checking = false;

  @override
  void initState() { super.initState(); reset(); }

  void reset() {
    cards = ['Cat', 'Cat', 'Dog', 'Dog', 'Fish', 'Fish', 'Bird', 'Bird'];
    cards.shuffle(Random());
    matched.clear(); revealed.clear(); checking = false;
  }

  void reveal(int i) {
    if (checking || matched.contains(i) || revealed.contains(i)) return;
    setState(() => revealed.add(i));
    if (revealed.length < 2) return;
    if (cards[revealed[0]] == cards[revealed[1]]) {
      setState(() { matched.addAll(revealed); revealed.clear(); });
    } else {
      checking = true;
      Future.delayed(const Duration(milliseconds: 850), () {
        if (mounted) setState(() { revealed.clear(); checking = false; });
      });
    }
  }

  IconData iconFor(String name) => switch (name) {
    'Cat' => Icons.pets_rounded,
    'Dog' => Icons.cruelty_free_rounded,
    'Fish' => Icons.set_meal_rounded,
    _ => Icons.flutter_dash_rounded,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Memory Match')),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(18),
      child: Column(children: [
        Text(matched.length == cards.length
          ? 'Amazing! All pairs matched!'
          : 'Find two matching pictures',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900,
            color: jashuInk)),
        const SizedBox(height: 8),
        Text('${matched.length ~/ 2} / 4 pairs'),
        const SizedBox(height: 22),
        Expanded(child: GridView.builder(
          itemCount: cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 12,
            mainAxisSpacing: 12, childAspectRatio: 1.1),
          itemBuilder: (context, i) {
            final faceUp = revealed.contains(i) || matched.contains(i);
            return Material(color: faceUp ? jashuMint : jashuLavender,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(onTap: () => reveal(i),
                borderRadius: BorderRadius.circular(20),
                child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(faceUp ? iconFor(cards[i]) : Icons.question_mark_rounded,
                      size: 46, color: jashuPurple),
                    if (faceUp) Text(cards[i], style: const TextStyle(fontSize: 17,
                      fontWeight: FontWeight.bold)),
                  ])),
            );
          },
        )),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => setState(reset),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Play again')),
      ]))),
  );
}

class FlashcardScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> cards;
  const FlashcardScreen({required this.title, required this.cards, super.key});
  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final tts = FlutterTts();
  int index = 0;
  @override
  void dispose() { tts.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(22),
      child: Column(children: [
        Text('${index + 1} / ${widget.cards.length}',
          style: const TextStyle(color: jashuPurple)),
        const SizedBox(height: 17),
        Expanded(child: Container(width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(color: jashuLavender,
            borderRadius: BorderRadius.circular(26)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(widget.cards[index].emoji,
              style: const TextStyle(fontSize: 91), textAlign: TextAlign.center),
            const SizedBox(height: 22),
            Text(widget.cards[index].title, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 39,
                fontWeight: FontWeight.w900, color: jashuInk)),
            const SizedBox(height: 12),
            Text(widget.cards[index].explanation, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 15),
            FilledButton.icon(onPressed: () async {
              await tts.setLanguage('en-IN');
              await tts.speak(widget.cards[index].explanation);
            }, icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Listen')),
          ]))),
        const SizedBox(height: 17),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          OutlinedButton.icon(onPressed: index == 0 ? null :
            () => setState(() => index--),
            icon: const Icon(Icons.arrow_back), label: const Text('Back')),
          FilledButton.icon(onPressed: () => setState(() => index =
              (index + 1) % widget.cards.length),
            icon: const Icon(Icons.arrow_forward), label: const Text('Next')),
        ]),
      ]))),
  );
}
