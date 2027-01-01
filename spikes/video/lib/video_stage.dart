import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class VideoStage extends StatelessWidget {
  const new(this.controller, {super.key});

  final VideoPlayerController? controller;

  @override
  Widget build(BuildContext context) {
    final video = controller;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: video == null
            ? null
            : AspectRatio(
                aspectRatio: video.value.aspectRatio,
                child: VideoPlayer(video),
              ),
      ),
    );
  }
}
