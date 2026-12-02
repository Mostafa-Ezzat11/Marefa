
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class CourseVideoView extends StatefulWidget {
  final String videoUrl;
  final String title;

  const CourseVideoView({
    super.key,
    required this.videoUrl,
    required this.title,
  });

  @override
  State<CourseVideoView> createState() => _CourseVideoViewState();
}

class _CourseVideoViewState extends State<CourseVideoView> {
  YoutubePlayerController? controller;

  @override
  void initState() {
    super.initState();

    final videoId =
        YoutubePlayerController.convertUrlToId(widget.videoUrl);

    if (videoId != null) {
      controller = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: false,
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
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF2E7D5B),
        foregroundColor: Colors.white,
      ),
      body: controller == null
          ? const Center(
              child: Text('Invalid YouTube video link'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                YoutubePlayer(
                  controller: controller!,
                  aspectRatio: 16 / 9,
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
