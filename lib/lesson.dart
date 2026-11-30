import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

// 'Level|Topic': 'YouTube video ID'
const videos = <String, String>{
  'SHS|Plane Geometry': '74RcUjxErCg',
};

class LessonScreen extends StatefulWidget {
  const LessonScreen(
      {super.key, required this.level, required this.topic});

  final String level;
  final String topic;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  YoutubePlayerController? controller;

  @override
  void initState() {
    super.initState();
    final id = videos['${widget.level}|${widget.topic}'];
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
      appBar: AppBar(title: Text(widget.topic)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Video', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          if (controller != null)
            YoutubePlayer(controller: controller!)
          else
            const Text('Video coming soon'),
          const ListTile(
            leading: Icon(Icons.headphones),
            title: Text('Audio'),
            subtitle: Text('Coming soon'),
          ),
          const ListTile(
            leading: Icon(Icons.description),
            title: Text('Files'),
            subtitle: Text('Coming soon'),
          ),
        ],
      ),
    );
  }
}
