import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

const supabaseHost = 'dqpwwzwddmqdgqoezmxa.supabase.co';
const supabaseKey = 'sb_publishable_d1tg3f1W6G2R-2jhgtQD5A_G-tC3pso';

String? videoId(String url) => RegExp(
        r'(?:v=|youtu\.be/|shorts/|embed/|live/)([A-Za-z0-9_-]{11})')
    .firstMatch(url)
    ?.group(1);

class LessonScreen extends StatefulWidget {
  const LessonScreen(
      {super.key, required this.level, required this.topic});

  final String level;
  final String topic;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late Future<List<dynamic>> lessons;

  @override
  void initState() {
    super.initState();
    lessons = fetchLessons();
  }

  Future<List<dynamic>> fetchLessons() async {
    final uri = Uri.https(supabaseHost, '/rest/v1/lessons', {
      'select': '*',
      'level': 'eq.${widget.level}',
      'topic': 'eq.${widget.topic}',
      'order': 'created_at.asc',
    });
    final response = await http.get(uri, headers: {
      'apikey': supabaseKey,
    }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Error ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  }

  Future<void> open(String type, String title, String url) async {
    if (type == 'video' && videoId(url) != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoScreen(title: title, url: url),
        ),
      );
      return;
    }
    final ok = await launchUrl(Uri.parse(url),
        mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this lesson')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic)),
      body: FutureBuilder<List<dynamic>>(
        future: lessons,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    lessons = fetchLessons();
                  });
                },
                child: const Text('Could not load. Tap to retry'),
              ),
            );
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Lessons coming soon'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in list)
                Card(
                  child: ListTile(
                    leading: Icon(item['type'] == 'audio'
                        ? Icons.headphones
                        : item['type'] == 'file'
                            ? Icons.description
                            : Icons.play_circle),
                    title: Text(item['title'] as String),
                    onTap: () => open(
                      item['type'] as String,
                      item['title'] as String,
                      item['url'] as String,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  YoutubePlayerController? controller;

  @override
  void initState() {
    super.initState();
    final id = videoId(widget.url);
    if (id != null) {
      controller = YoutubePlayerController.fromVideoId(
        videoId: id,
        autoPlay: false,
        params: const YoutubePlayerParams(showFullscreenButton: true),
      );
    }
  }

  @override
  void dispose() {
    controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: controller != null
            ? YoutubePlayer(controller: controller!)
            : const Text('Invalid YouTube link'),
      ),
    );
  }
}
// END
