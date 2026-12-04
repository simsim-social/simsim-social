import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerView extends StatefulWidget {
  final String url;
  const VideoPlayerView({super.key, required this.url});
  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}
class _VideoPlayerViewState extends State<VideoPlayerView> {
  late final VideoPlayerController controller;
  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) { if (mounted) setState(() {}); controller.setLooping(true); controller.play(); });
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => controller.value.isInitialized
    ? GestureDetector(onTap: () => controller.value.isPlaying ? controller.pause() : controller.play(),
      child: SizedBox.expand(child: FittedBox(fit: BoxFit.cover,
        child: SizedBox(width: controller.value.size.width, height: controller.value.size.height,
          child: VideoPlayer(controller)))))
    : const Center(child: CircularProgressIndicator(color: Color(0xFF8B2CF5)));
}
