import 'package:video_player/video_player.dart';

abstract interface class Outputs {
  Future<List<Uri>> samples();

  Future<Uri?> convert(Uri sample);

  Future<void> open();

  void show(VideoPlayerController? controller, Uri? video);

  void startMeasuring();

  String measured();
}
