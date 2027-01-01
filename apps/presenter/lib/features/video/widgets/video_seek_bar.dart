import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/video/video_time_text.dart';
import 'package:presenter/output/video_clip.dart';

class VideoSeekBar extends StatefulWidget {
  const new({required this.clip, required this.onSeek, super.key});

  final VideoClip clip;
  final ValueChanged<Duration> onSeek;

  @override
  State<VideoSeekBar> createState() => _VideoSeekBarState();
}

class _VideoSeekBarState extends State<VideoSeekBar> {
  static const double _timeWidth = 56;

  bool _isDragging = false;
  double _dragged = 0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.clip.moment,
    builder: (_, moment, _) {
      final length = moment.duration.inMilliseconds.toDouble();
      final milliseconds = _isDragging
          ? _dragged
          : moment.position.inMilliseconds.toDouble();
      final position = Duration(
        milliseconds: milliseconds.clamp(0, length).round(),
      );
      return Row(
        spacing: Spacing.small,
        children: [
          _time(context, 'video-elapsed', 'Lleva', videoTimeText(position)),
          Expanded(
            child: Slider(
              key: const ValueKey('video-position'),
              max: length,
              value: position.inMilliseconds.toDouble(),
              semanticFormatterCallback: (value) =>
                  videoTimeText(Duration(milliseconds: value.round())),
              onChangeStart: (_) => _isDragging = true,
              onChanged: _move,
              onChangeEnd: (value) {
                setState(() => _isDragging = false);
                _seek(value);
              },
            ),
          ),
          _time(
            context,
            'video-remaining',
            'Falta',
            '-${videoTimeText(moment.duration - position)}',
          ),
        ],
      );
    },
  );

  Widget _time(BuildContext context, String key, String label, String text) =>
      SizedBox(
        width: _timeWidth,
        child: Text(
          text,
          key: ValueKey(key),
          semanticsLabel: '$label ${text.replaceFirst('-', '')}',
          textAlign: TextAlign.center,
          maxLines: 1,
          style: TextStyle(fontSize: 13, color: context.palette.mutedText),
        ),
      );

  void _move(double value) =>
      _isDragging ? setState(() => _dragged = value) : _seek(value);

  void _seek(double value) =>
      widget.onSeek(Duration(milliseconds: value.round()));
}
