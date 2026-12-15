
class NurseryRhyme {
  final String title;
  final String language;
  final String lyrics;
  final String category;

  const NurseryRhyme({
    required this.title,
    required this.language,
    required this.lyrics,
    this.category = 'General',
  });
}

class BedtimeStory {
  final String title;
  final String language;
  final String content;
  final String category;

  const BedtimeStory({
    required this.title,
    required this.language,
    required this.content,
    this.category = 'Moral Stories',
  });
}

class LearningQuestion {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String category;

  const LearningQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.category = 'General',
  });

  bool isCorrect(String answer) {
    return answer == correctAnswer;
  }
}

class JashuVideo {
  final String title;
  final String youtubeId;
  final String category;
  final bool isApproved;

  const JashuVideo({
    required this.title,
    required this.youtubeId,
    this.category = 'Kids Videos',
    this.isApproved = false,
  });

  String get thumbnailUrl =>
      'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg';

  String get embedUrl =>
      'https://www.youtube.com/embed/$youtubeId';
}
