import 'package:flutter/material.dart';
import 'package:jashus_little_world/theme/jashu_colors.dart';
import '../main.dart' show jashuInk, jashuLavender, jashuMint, jashuPeach, jashuPurple;
import '../models.dart';

class ParentSettingsScreen extends StatefulWidget {
  final AppLibrary initialLibrary;
  const ParentSettingsScreen({required this.initialLibrary, super.key});
  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  late AppLibrary library;
  final videoUrl = TextEditingController();
  final videoTitle = TextEditingController();
  final channelUrl = TextEditingController();
  bool loadingChannel = false;

  @override
  void initState() {
    super.initState();
    library = AppLibrary(
      videos: List<ApprovedVideo>.of(widget.initialLibrary.videos),
      channels: List<ApprovedChannel>.of(widget.initialLibrary.channels),
      screenMinutes: widget.initialLibrary.screenMinutes,
    );
  }

  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> addVideo() async {
    final id = youtubeVideoId(videoUrl.text);
    if (id == null) { notify('Please enter a valid YouTube video or Shorts URL.'); return; }
    if (library.videos.any((video) => video.id == id)) {
      notify('This video is already approved.'); return;
    }
    setState(() {
      library.videos.add(ApprovedVideo(id: id,
        title: videoTitle.text.trim().isEmpty ? 'Approved YouTube video' : videoTitle.text.trim()));
      videoUrl.clear(); videoTitle.clear();
    });
    await library.save();
    notify('Video approved. It will play inside Jashu.');
  }

  Future<void> addChannel() async {
    if (ChannelLocator.fromUrl(channelUrl.text) == null) {
      notify('Use a YouTube /@handle, /channel/UC..., or /user/name link.');
      return;
    }
    setState(() => loadingChannel = true);
    try {
      final preview = await const YoutubeChannelService().previewChannel(channelUrl.text.trim());
      if (!mounted) return;
      final approved = await Navigator.of(context).push<List<ApprovedVideo>>(
        MaterialPageRoute(builder: (_) => ChannelReviewScreen(preview: preview)));
      if (!mounted || approved == null || approved.isEmpty) return;
      setState(() {
        if (!library.channels.any((c) => c.id == preview.channel.id)) {
          library.channels.add(preview.channel);
        }
        for (final v in approved) {
          if (!library.videos.any((old) => old.id == v.id)) library.videos.add(v);
        }
        channelUrl.clear();
      });
      await library.save();
      notify('Approved ${approved.length} channel videos.');
    } catch (error) {
      notify(error is FormatException ? error.message :
        'Unable to load the channel. Check the connection and API configuration.');
    } finally {
      if (mounted) setState(() => loadingChannel = false);
    }
  }

  Future<void> removeVideo(ApprovedVideo video) async {
    setState(() => library.videos.removeWhere((v) => v.id == video.id));
    await library.save();
  }

  Future<void> removeChannel(ApprovedChannel channel) async {
    setState(() {
      library.channels.removeWhere((c) => c.id == channel.id);
      library.videos.removeWhere((v) => v.channelId == channel.id);
    });
    await library.save();
  }

  @override
  void dispose() {
    videoUrl.dispose(); videoTitle.dispose(); channelUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Parent Settings'), actions: [
      TextButton(onPressed: () async {
        await library.save();
        if (context.mounted) Navigator.pop(context);
      }, child: const Text('Done')),
    ]),
    body: ListView(padding: const EdgeInsets.all(17), children: [
      const Card(color: jashuLavender, child: Padding(padding: EdgeInsets.all(16),
        child: Text('Only videos you explicitly approve appear in your child\'s reels. Adding a channel lets you REVIEW its recent videos; it does not automatically approve new uploads.',
          style: TextStyle(fontSize: 15, height: 1.4)))),
      const SizedBox(height: 20),
      const Text('Add one YouTube video', style: TextStyle(fontSize: 21,
        fontWeight: FontWeight.w900, color: jashuInk)),
      const SizedBox(height: 8),
      TextField(controller: videoUrl, keyboardType: TextInputType.url,
        decoration: const InputDecoration(labelText: 'Paste YouTube video or Shorts URL',
          border: OutlineInputBorder(), prefixIcon: Icon(Icons.link_rounded))),
      const SizedBox(height: 9),
      TextField(controller: videoTitle,
        decoration: const InputDecoration(labelText: 'Optional display title',
          border: OutlineInputBorder())),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: addVideo, icon: const Icon(Icons.add_circle),
        label: const Text('Approve this video')),
      const SizedBox(height: 25),
      const Text('Add a YouTube channel', style: TextStyle(fontSize: 21,
        fontWeight: FontWeight.w900, color: jashuInk)),
      const SizedBox(height: 8),
      TextField(controller: channelUrl, keyboardType: TextInputType.url,
        decoration: const InputDecoration(labelText: 'Paste channel URL: youtube.com/@handle',
          border: OutlineInputBorder(), prefixIcon: Icon(Icons.ondemand_video))),
      const SizedBox(height: 9),
      FilledButton.tonalIcon(onPressed: loadingChannel ? null : addChannel,
        icon: loadingChannel
          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.fact_check_rounded),
        label: Text(loadingChannel ? 'Loading channel...' : 'Preview and approve channel videos')),
      const SizedBox(height: 8),
      Text(youtubeApiKey.isEmpty
        ? 'Channel import needs a YouTube Data API key. Add GitHub Actions secret YOUTUBE_API_KEY and rebuild. Video URLs already work without a key.'
        : 'YouTube API key configured. Review the videos before adding them.',
        style: const TextStyle(fontSize: 13, color: jashuPurple)),
      const SizedBox(height: 28),
      const Text('Screen-time break', style: TextStyle(fontSize: 21,
        fontWeight: FontWeight.w900, color: jashuInk)),
      Text('${library.screenMinutes} minutes of app time'),
      Slider(value: library.screenMinutes.toDouble(), min: 10, max: 60,
        divisions: 10, label: '${library.screenMinutes} min',
        onChanged: (v) => setState(() => library.screenMinutes = v.round()),
        onChangeEnd: (_) => library.save()),
      const SizedBox(height: 20),
      Text('Approved videos (${library.videos.length})',
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      if (library.videos.isEmpty)
        const Padding(padding: EdgeInsets.symmetric(vertical: 12),
          child: Text('No videos approved yet.')),
      for (final video in library.videos)
        Card(color: jashuMint, child: ListTile(
          leading: const Icon(Icons.play_circle, color: jashuPurple),
          title: Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(video.channelName.isEmpty ? video.id : video.channelName),
          trailing: IconButton(tooltip: 'Remove video',
            icon: const Icon(Icons.delete_outline), onPressed: () => removeVideo(video)),
        )),
      const SizedBox(height: 15),
      Text('Approved channels (${library.channels.length})',
        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      for (final channel in library.channels)
        Card(color: jashuPeach, child: ListTile(
          leading: const Icon(Icons.video_library, color: jashuPurple),
          title: Text(channel.name),
          subtitle: Text('${library.videos.where((v) => v.channelId == channel.id).length} approved videos'),
          trailing: IconButton(tooltip: 'Remove channel and its videos',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => removeChannel(channel)),
        )),
      const SizedBox(height: 24),
      const Text('Parent gate is a simple math question, not a secure PIN. YouTube controls and recommended content remain provider-controlled. Please supervise viewing.',
        style: TextStyle(fontSize: 13, color: jashuPurple)),
      const SizedBox(height: 20),
    ]),
  );
}

class ChannelReviewScreen extends StatefulWidget {
  final ChannelPreview preview;
  const ChannelReviewScreen({required this.preview, super.key});
  @override
  State<ChannelReviewScreen> createState() => _ChannelReviewScreenState();
}

class _ChannelReviewScreenState extends State<ChannelReviewScreen> {
  final Set<String> selected = {};

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.preview.channel.name)),
    body: Column(children: [
      const Padding(padding: EdgeInsets.all(17), child: Text(
        'Choose only the videos you want your child to see. New channel uploads are NOT added automatically.',
        style: TextStyle(fontSize: 16, height: 1.4))),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        TextButton(onPressed: () => setState(() => selected.addAll(
          widget.preview.recentVideos.map((v) => v.id))),
          child: const Text('Select all shown')),
        TextButton(onPressed: () => setState(selected.clear),
          child: const Text('Clear selection')),
      ]),
      Expanded(child: ListView(children: [
        if (widget.preview.recentVideos.isEmpty)
          const Padding(padding: EdgeInsets.all(30),
            child: Text('No public videos were returned for this channel.')),
        for (final video in widget.preview.recentVideos)
          CheckboxListTile(
            value: selected.contains(video.id),
            onChanged: (value) => setState(() => value == true
              ? selected.add(video.id) : selected.remove(video.id)),
            title: Text(video.title, maxLines: 3, overflow: TextOverflow.ellipsis),
            secondary: Image.network('https://i.ytimg.com/vi/${video.id}/mqdefault.jpg',
              width: 76, errorBuilder: (_, error, stack) =>
                const Icon(Icons.smart_display_rounded)),
            controlAffinity: ListTileControlAffinity.trailing,
          ),
      ])),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(14),
        child: FilledButton.icon(
          onPressed: selected.isEmpty ? null : () => Navigator.of(context).pop(
            widget.preview.recentVideos.where((v) => selected.contains(v.id)).toList()),
          icon: const Icon(Icons.verified_rounded),
          label: Text('Approve ${selected.length} selected videos'),
        ))),
    ]),
  );
}
