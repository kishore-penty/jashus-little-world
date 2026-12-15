import 'package:flutter/material.dart';
import 'package:youtube_player/youtube_player.dart';
import '../main.dart' show jashuInk, jashuLavender, jashuPurple;
import '../models.dart';

class VideosScreen extends StatefulWidget {
  final List<ApprovedVideo> videos;
  final List<ApprovedChannel> channels;
  const VideosScreen({required this.videos, required this.channels, super.key});
  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  String selectedChannel = '';

  @override
  void didUpdateWidget(covariant VideosScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (selectedChannel.isNotEmpty &&
        !widget.channels.any((c) => c.id == selectedChannel)) {
      selectedChannel = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = selectedChannel.isEmpty
      ? widget.videos
      : widget.videos.where((v) => v.channelId == selectedChannel).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(17, 12, 17, 8), child: Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('Little Reels', style: TextStyle(fontSize: 25,
            fontWeight: FontWeight.w900, color: jashuInk)),
            Text('Only videos a parent has approved')]
        )),
        const Icon(Icons.shield_rounded, color: jashuPurple, size: 30),
      ])),
      if (widget.channels.isNotEmpty)
        SizedBox(height: 48, child: ListView(scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(
            label: const Text('All videos'),
            selected: selectedChannel.isEmpty,
            onSelected: (_) => setState(() => selectedChannel = ''))),
          for (final channel in widget.channels)
            Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(
              label: Text(channel.name, maxLines: 1),
              selected: selectedChannel == channel.id,
              onSelected: (_) => setState(() => selectedChannel = channel.id))),
        ])),
      Expanded(child: filtered.isEmpty
        ? const _NoVideos()
        : PageView.builder(
            key: ValueKey(selectedChannel),
            scrollDirection: Axis.vertical,
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final video = filtered[index];
              return _VideoCover(video: video, index: index + 1,
                total: filtered.length);
            },
          )),
    ]);
  }
}

class _NoVideos extends StatelessWidget {
  const _NoVideos();
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(26),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.video_library_rounded, size: 78, color: jashuPurple),
      const SizedBox(height: 18),
      const Text('Your video garden is waiting!',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center),
      const SizedBox(height: 12),
      const Text('A grown-up can add YouTube videos or review a channel in Parent Settings.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
    ])));
}

class _VideoCover extends StatelessWidget {
  final ApprovedVideo video;
  final int index;
  final int total;
  const _VideoCover({required this.video, required this.index, required this.total});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
    child: ClipRRect(borderRadius: BorderRadius.circular(26),
      child: Stack(fit: StackFit.expand, children: [
        Container(color: const Color(0xFF302845)),
        Image.network('https://i.ytimg.com/vi/${video.id}/hqdefault.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, error, stack) => const Center(child: Icon(
            Icons.smart_display_rounded, color: Colors.white, size: 90))),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.black12, Colors.transparent, Colors.black87],
          stops: [0.0, 0.43, 1.0]))),
        Center(child: Material(color: Colors.white.withValues(alpha: 0.9),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Play approved video inside Jashu',
            padding: const EdgeInsets.all(22),
            iconSize: 45,
            color: jashuPurple,
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => JashuPlayerScreen(video: video))),
          ))),
        Positioned(left: 20, right: 20, bottom: 24,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(video.title, maxLines: 3, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 21,
                fontWeight: FontWeight.w900)),
            if (video.channelName.isNotEmpty) ...[
              const SizedBox(height: 7),
              Text(video.channelName, style: const TextStyle(
                color: Colors.white70, fontSize: 14)),
            ],
            const SizedBox(height: 11),
            Text('$index of $total   |   Swipe up for next',
              style: const TextStyle(color: Colors.white70)),
          ])),
        const Positioned(top: 15, left: 15,
          child: Chip(label: Text('YouTube  |  Parent approved'),
            backgroundColor: jashuLavender)),
      ])),
  );
}

class JashuPlayerScreen extends StatefulWidget {
  final ApprovedVideo video;
  const JashuPlayerScreen({required this.video, super.key});
  @override
  State<JashuPlayerScreen> createState() => _JashuPlayerScreenState();
}

class _JashuPlayerScreenState extends State<JashuPlayerScreen> {
  late final YoutubePlayerController controller;

  @override
  void initState() {
    super.initState();
    controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.id,
      autoPlay: false,
      onNavigationRequest: (request) {
        // Prevent links inside the native YouTube player from leaving Jashu.
        // Player controls without a navigation URL still work.
        if (request.uri != null) return NavigationDecision.prevent;
        return NavigationDecision.navigate;
      },
    );
  }

  @override
  void dispose() { controller.close(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Jashu Videos')),
    body: SafeArea(child: ListView(children: [
      const SizedBox(height: 12),
      AspectRatio(aspectRatio: 16 / 9, child: YoutubePlayer(controller: controller)),
      Padding(padding: const EdgeInsets.all(22), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.video.title, style: const TextStyle(fontSize: 22,
            color: jashuInk, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (widget.video.channelName.isNotEmpty)
            Text(widget.video.channelName, style: const TextStyle(
              fontSize: 15, color: jashuPurple)),
          const SizedBox(height: 20),
          const Card(color: jashuLavender, child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('This video plays inside Jashu using the official YouTube player. YouTube may display its own controls, recommendations, or links. An adult should supervise viewing.',
              style: TextStyle(fontSize: 14)))),
        ])),
    ])),
  );
}
