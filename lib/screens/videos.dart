
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final TextEditingController urlController = TextEditingController();
  final List<String> videoIds = [];
  final PageController pageController = PageController();

  YoutubePlayerController? playerController;
  int currentIndex = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadVideos();
  }

  Future<void> loadVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('jashu_videos') ?? [];

    if (!mounted) return;

    setState(() {
      videoIds.addAll(saved);
      loading = false;
    });

    if (videoIds.isNotEmpty) {
      initializePlayer(videoIds.first);
    }
  }

  void initializePlayer(String videoId) {
    playerController?.close();

    playerController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        enableCaption: true,
      ),
    );

    if (mounted) setState(() {});
  }

  String? extractVideoId(String input) {
    final text = input.trim();

    if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(text)) {
      return text;
    }

    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != 'https') return null;

    final host = uri.host.toLowerCase();

    if (host == 'youtu.be' || host == 'www.youtu.be') {
      final segments = uri.pathSegments;
      if (segments.isNotEmpty) {
        return validId(segments.first);
      }
    }

    if (host == 'youtube.com' ||
        host == 'www.youtube.com' ||
        host == 'm.youtube.com') {
      final watchId = uri.queryParameters['v'];
      if (watchId != null) return validId(watchId);

      final segments = uri.pathSegments;
      if (segments.length >= 2 &&
          ['shorts', 'embed', 'live'].contains(segments.first)) {
        return validId(segments[1]);
      }
    }

    return null;
  }

  String? validId(String id) {
    return RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(id)
        ? id
        : null;
  }

  Future<void> addVideo() async {
    final id = extractVideoId(urlController.text);

    if (id == null) {
      showMessage(
        'Enter a YouTube video or Shorts URL. '
        'Channel imports require separate API integration.',
      );
      return;
    }

    if (videoIds.contains(id)) {
      showMessage('This video is already added.');
      return;
    }

    setState(() {
      videoIds.add(id);
      urlController.clear();
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('jashu_videos', videoIds);

    if (videoIds.length == 1) {
      initializePlayer(id);
    }

    showMessage('Video added successfully!');
  }

  Future<void> removeVideo(int index) async {
    if (index < 0 || index >= videoIds.length) return;

    setState(() {
      videoIds.removeAt(index);
      if (currentIndex >= videoIds.length) {
        currentIndex = videoIds.isEmpty ? 0 : videoIds.length - 1;
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('jashu_videos', videoIds);

    if (videoIds.isEmpty) {
      playerController?.close();
      playerController = null;
      if (mounted) setState(() {});
    } else {
      initializePlayer(videoIds[currentIndex]);
      if (pageController.hasClients) {
        pageController.jumpToPage(currentIndex);
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    urlController.dispose();
    pageController.dispose();
    playerController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F4),
      appBar: AppBar(
        title: const Text('Jashu Videos'),
        backgroundColor: const Color(0xFFFFD9E8),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text(
                        'My Little Video World',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF7755BD),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: urlController,
                        decoration: const InputDecoration(
                          hintText: 'Paste YouTube video URL',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.link),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: addVideo,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Video'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: videoIds.isEmpty
                      ? const Center(
                          child: Text(
                            'No videos yet.\nAdd your first YouTube video!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : PageView.builder(
                          controller: pageController,
                          scrollDirection: Axis.vertical,
                          itemCount: videoIds.length,
                          onPageChanged: (index) {
                            currentIndex = index;
                            initializePlayer(videoIds[index]);
                          },
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  if (index == currentIndex &&
                                      playerController != null)
                                    YoutubePlayer(
                                      controller: playerController!,
                                      aspectRatio: 16 / 9,
                                    )
                                  else
                                    const AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  const SizedBox(height: 18),
                                  Text(
                                    'Video ${index + 1} of ${videoIds.length}',
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    onPressed: () => removeVideo(index),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Remove Video'),
                                  ),
                                  const SizedBox(height: 15),
                                  const Text(
                                    'Swipe up for the next video',
                                    style: TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
