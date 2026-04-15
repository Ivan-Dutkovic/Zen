import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:http/http.dart' as http;

const String youtubeApiKey = dotenv.env['YOUR_YOUTUBE_API_KEY']!;

class VideoItem {
  final String videoId;
  final String title;
  final String thumbnailMediumUrl;
  final String thumbnailDefaultUrl;
  final String thumbnailHighUrl;
  final String channelTitle;

  VideoItem({
    required this.videoId,
    required this.title,
    required this.thumbnailMediumUrl,
    required this.thumbnailDefaultUrl,
    required this.thumbnailHighUrl,
    required this.channelTitle,
  });
}

Future<List<VideoItem>> fetchVideos(String query) async {
  query.replaceAll(" ", "%20");
  final uri =
      "https://www.googleapis.com/youtube/v3/search?part=snippet&key=$youtubeApiKey&type=video&q=$query";
  debugPrint(uri);
  try {
    final response = await http.get(Uri.parse(uri));
    if (response.statusCode == 200) {
      final jsonMap = json.decode(response.body);
      final items = jsonMap['items'] as List<dynamic>;

      return items.map((item) {
        var unescape = HtmlUnescape();
        final id = item['id']['videoId'];
        final title = unescape.convert(item['snippet']['title']);
        final channelTitle = unescape.convert(item['snippet']['channelTitle']);
        final thumbnailMediumUrl =
            item['snippet']['thumbnails']['medium']['url'];
        final thumbnailDefaultUrl =
            item['snippet']['thumbnails']['default']['url'];
        final thumbnailHighUrl = item['snippet']['thumbnails']['high']['url'];

        return VideoItem(
          videoId: id,
          title: title,
          thumbnailMediumUrl: thumbnailMediumUrl,
          thumbnailDefaultUrl: thumbnailDefaultUrl,
          thumbnailHighUrl: thumbnailHighUrl,
          channelTitle: channelTitle,
        );
      }).toList();
    } else {
      throw Exception('Failed to load videos');
    }
  } catch (e) {
    return List<VideoItem>.empty();
  }
}

Future<VideoItem> fetchVideoById(String id) async {
  final uri =
      "https://www.googleapis.com/youtube/v3/videos?part=snippet%2CcontentDetails%2Cstatistics&id=$id&key=$youtubeApiKey";
  debugPrint(uri);
  try {
    final response = await http.get(Uri.parse(uri));
    if (response.statusCode == 200) {
      final jsonMap = json.decode(response.body);
      final items = jsonMap['items'] as List<dynamic>;

      if (items.isNotEmpty) {
        var unescape = HtmlUnescape();
        final item = items.first;
        final id = item['id'];
        final title = unescape.convert(item['snippet']['title']);
        final channelTitle = unescape.convert(item['snippet']['channelTitle']);
        final thumbnailMediumUrl =
            item['snippet']['thumbnails']['medium']['url'];
        final thumbnailDefaultUrl =
            item['snippet']['thumbnails']['default']['url'];
        final thumbnailHighUrl = item['snippet']['thumbnails']['high']['url'];

        return VideoItem(
          videoId: id,
          title: title,
          thumbnailMediumUrl: thumbnailMediumUrl,
          thumbnailDefaultUrl: thumbnailDefaultUrl,
          thumbnailHighUrl: thumbnailHighUrl,
          channelTitle: channelTitle,
        );
      } else {
        throw Exception('No videos found');
      }
    } else {
      throw Exception('Failed to load videos');
    }
  } catch (e) {
    debugPrint('Error fetching video: $e');
    return VideoItem(
      videoId: "",
      title: "",
      thumbnailMediumUrl: "",
      thumbnailDefaultUrl: "",
      thumbnailHighUrl: "",
      channelTitle: "",
    );
  }
}
