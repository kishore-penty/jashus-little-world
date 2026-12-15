import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String youtubeApiKey = String.fromEnvironment('YOUTUBE_API_KEY');

String? youtubeVideoId(String input) {
  final raw = input.trim();
  if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(raw)) return raw;
  final uri = Uri.tryParse(raw);
  if (uri == null || uri.scheme != 'https') return null;
  final host = uri.host.toLowerCase();
  String? candidate;
  if (host == 'youtu.be') {
    if (uri.pathSegments.isNotEmpty) candidate = uri.pathSegments.first;
  } else if (host == 'youtube.com' || host == 'www.youtube.com' ||
      host == 'm.youtube.com' || host == 'music.youtube.com' ||
      host == 'www.youtube-nocookie.com') {
    final segments = uri.pathSegments;
    if (segments.isNotEmpty && segments.first == 'watch') {
      candidate = uri.queryParameters['v'];
    } else if (segments.length >= 2 &&
        (segments.first == 'shorts' || segments.first == 'embed' ||
         segments.first == 'live')) {
      candidate = segments[1];
    }
  }
  return candidate != null && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(candidate)
      ? candidate : null;
}

class ChannelLocator {
  final String? channelId;
  final String? handle;
  final String? username;
  const ChannelLocator({this.channelId, this.handle, this.username});

  static ChannelLocator? fromUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed.startsWith('https://')
        ? trimmed : 'https://$trimmed');
    if (uri == null || uri.scheme != 'https') return null;
    if (!{'youtube.com', 'www.youtube.com', 'm.youtube.com'}
        .contains(uri.host.toLowerCase())) return null;
    final segments = uri.pathSegments.where((part) => part.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    if (segments.first.startsWith('@')) {
      return ChannelLocator(handle: Uri.decodeComponent(segments.first));
    }
    if (segments.length >= 2 && segments.first == 'channel' &&
        RegExp(r'^UC[A-Za-z0-9_-]{22}$').hasMatch(segments[1])) {
      return ChannelLocator(channelId: segments[1]);
    }
    if (segments.length >= 2 && segments.first == 'user') {
      return ChannelLocator(username: segments[1]);
    }
    return null;
  }
}

class ApprovedVideo {
  final String id;
  final String title;
  final String channelId;
  final String channelName;

  const ApprovedVideo({required this.id, required this.title,
    this.channelId = '', this.channelName = ''});

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'channelId': channelId,
    'channelName': channelName,
  };

  static ApprovedVideo? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    if (id is! String || !RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)) {
      return null;
    }
    return ApprovedVideo(
      id: id,
      title: value['title'] is String ? value['title'] as String : 'Approved video',
      channelId: value['channelId'] is String ? value['channelId'] as String : '',
      channelName: value['channelName'] is String ? value['channelName'] as String : '',
    );
  }
}

class ApprovedChannel {
  final String id;
  final String name;
  final String url;
  const ApprovedChannel({required this.id, required this.name, required this.url});
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'url': url};
  static ApprovedChannel? fromJson(Object? value) {
    if (value is! Map || value['id'] is! String || value['name'] is! String) {
      return null;
    }
    return ApprovedChannel(
      id: value['id'] as String,
      name: value['name'] as String,
      url: value['url'] is String ? value['url'] as String : '',
    );
  }
}

class AppLibrary {
  final List<ApprovedVideo> videos;
  final List<ApprovedChannel> channels;
  int screenMinutes;

  AppLibrary({List<ApprovedVideo>? videos, List<ApprovedChannel>? channels,
    this.screenMinutes = 20})
      : videos = videos ?? [], channels = channels ?? [];

  static Future<AppLibrary> load() async {
    final prefs = await SharedPreferences.getInstance();
    List<T> parseList<T>(String key, T? Function(Object?) parse) {
      try {
        final raw = jsonDecode(prefs.getString(key) ?? '[]');
        if (raw is! List) return [];
        return raw.map(parse).whereType<T>().toList();
      } catch (_) { return []; }
    }
    final videos = parseList<ApprovedVideo>('approved_videos_v3', ApprovedVideo.fromJson);
    final channels = parseList<ApprovedChannel>('approved_channels_v3', ApprovedChannel.fromJson);
    // Migrate valid entries from the earlier Jashu app once.
    if (videos.isEmpty && !prefs.containsKey('migrated_old_videos_v3')) {
      for (final entry in prefs.getStringList('approvedVideos') ?? <String>[]) {
        final pieces = entry.split('|');
        if (pieces.length >= 2 && youtubeVideoId(pieces.first) != null) {
          videos.add(ApprovedVideo(id: pieces.first, title: pieces.skip(1).join('|')));
        } else if (youtubeVideoId(entry) != null) {
          videos.add(ApprovedVideo(id: youtubeVideoId(entry)!, title: 'Approved video'));
        }
      }
      await prefs.setBool('migrated_old_videos_v3', true);
    }
    final minutes = prefs.getInt('screen_minutes_v3') ?? prefs.getInt('minutes') ?? 20;
    return AppLibrary(videos: videos, channels: channels,
      screenMinutes: minutes.clamp(10, 60).toInt());
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('approved_videos_v3', jsonEncode(videos.map((v) => v.toJson()).toList()));
    await prefs.setString('approved_channels_v3', jsonEncode(channels.map((v) => v.toJson()).toList()));
    await prefs.setInt('screen_minutes_v3', screenMinutes);
  }
}

class ChannelPreview {
  final ApprovedChannel channel;
  final List<ApprovedVideo> recentVideos;
  const ChannelPreview(this.channel, this.recentVideos);
}

class YoutubeChannelService {
  const YoutubeChannelService();

  Future<Map<String, dynamic>> _getJson(String endpoint, Map<String, String> params) async {
    if (youtubeApiKey.isEmpty) {
      throw const FormatException('Add a YouTube Data API key in the GitHub Actions secret YOUTUBE_API_KEY to import channels. Individual video links work without a key.');
    }
    final uri = Uri.https('youtube.googleapis.com', '/youtube/v3/$endpoint', {
      ...params, 'key': youtubeApiKey,
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 16));
    if (response.statusCode != 200) {
      String message = 'YouTube returned HTTP ${response.statusCode}. Check the API key, YouTube Data API v3, and quota.';
      try {
        final json = jsonDecode(response.body);
        final detail = json['error']?['message'];
        if (detail is String) message = detail;
      } catch (_) {}
      throw FormatException(message);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected response from YouTube.');
    }
    return decoded;
  }

  Future<ChannelPreview> previewChannel(String url) async {
    final loc = ChannelLocator.fromUrl(url);
    if (loc == null) {
      throw const FormatException('Use a YouTube channel URL containing /@handle, /channel/UC..., or /user/name. Legacy /c/name links are not supported.');
    }
    final params = <String, String>{'part': 'snippet,contentDetails'};
    if (loc.channelId != null) {
      params['id'] = loc.channelId!;
    } else if (loc.handle != null) {
      params['forHandle'] = loc.handle!;
    } else {
      params['forUsername'] = loc.username!;
    }
    final data = await _getJson('channels', params);
    final items = data['items'];
    if (items is! List || items.isEmpty || items.first is! Map) {
      throw const FormatException('This public YouTube channel could not be found.');
    }
    final channelData = items.first as Map;
    final id = channelData['id'] as String? ?? '';
    final snippet = channelData['snippet'] as Map? ?? {};
    final title = snippet['title'] as String? ?? 'Approved channel';
    final details = channelData['contentDetails'] as Map? ?? {};
    final playlists = details['relatedPlaylists'] as Map? ?? {};
    final uploads = playlists['uploads'] as String? ?? '';
    if (id.isEmpty || uploads.isEmpty) {
      throw const FormatException('This channel does not expose a public uploads playlist.');
    }
    final playlist = await _getJson('playlistItems', {
      'part': 'snippet,contentDetails', 'playlistId': uploads, 'maxResults': '25',
    });
    final result = <ApprovedVideo>[];
    final playlistItems = playlist['items'];
    if (playlistItems is List) {
      for (final value in playlistItems) {
        if (value is! Map) continue;
        final info = value['snippet'] as Map? ?? {};
        final content = value['contentDetails'] as Map? ?? {};
        final videoId = (content['videoId'] ??
          (info['resourceId'] as Map?)?['videoId']) as String?;
        final videoTitle = info['title'] as String? ?? 'Channel video';
        if (videoId == null || youtubeVideoId(videoId) == null ||
            videoTitle == 'Private video' || videoTitle == 'Deleted video') continue;
        result.add(ApprovedVideo(id: videoId, title: videoTitle,
          channelId: id, channelName: title));
      }
    }
    // Exclude videos YouTube reports as private or not embeddable.
    if (result.isNotEmpty) {
      final metadata = await _getJson('videos', {
        'part': 'status',
        'id': result.map((video) => video.id).join(','),
      });
      final embeddable = <String>{};
      if (metadata['items'] is List) {
        for (final value in metadata['items'] as List) {
          if (value is! Map) continue;
          final status = value['status'] as Map? ?? {};
          if (value['id'] is String && status['embeddable'] == true &&
              status['privacyStatus'] == 'public') {
            embeddable.add(value['id'] as String);
          }
        }
      }
      result.removeWhere((video) => !embeddable.contains(video.id));
    }
    return ChannelPreview(ApprovedChannel(id: id, name: title, url: url), result);
  }
}
