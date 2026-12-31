import 'dart:async';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/features/files/picture_providers.dart';

class PictureThumbnail extends ConsumerStatefulWidget {
  const new({required this.picture, super.key});

  final Picture picture;

  @override
  ConsumerState<PictureThumbnail> createState() => _PictureThumbnailState();
}

class _PictureThumbnailState extends ConsumerState<PictureThumbnail> {
  static const double _aspectRatio = 16 / 9;
  static const _noticeStyle = TextStyle(fontSize: 13, color: Color(0xFFFFFFFF));

  ui.Image? _image;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(PictureThumbnail old) {
    super.didUpdateWidget(old);
    if (old.picture != widget.picture) unawaited(_load());
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _aspectRatio,
    child: ColoredBox(
      color: OutputStyle.black,
      child: _hasFailed
          ? const Center(
              child: Text(
                'No se encuentra',
                textAlign: TextAlign.center,
                style: _noticeStyle,
              ),
            )
          : RawImage(image: _image, fit: BoxFit.contain),
    ),
  );

  Future<void> _load() async {
    final wanted = widget.picture;
    bool isWanted() => mounted && widget.picture == wanted;
    final image = await ref
        .read(thumbnailCacheProvider)
        .load(wanted, isWanted: isWanted);
    if (!isWanted()) return image?.dispose();
    setState(() {
      _image?.dispose();
      _image = image;
      _hasFailed = image == null;
    });
  }
}
