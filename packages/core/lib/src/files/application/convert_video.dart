import 'package:core/src/assets/ports/asset_store.dart';
import 'package:core/src/files/domain/added_files.dart';
import 'package:core/src/files/domain/service_file.dart';
import 'package:core/src/files/domain/service_file_name.dart';
import 'package:core/src/files/ports/video_converter.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/shared/new_id.dart';

class ConvertVideo {
  const new({
    required this._store,
    required this._converter,
    required this._canOpenVideo,
  });

  static const _extension = 'mov';

  final AssetStore _store;
  final VideoConverter _converter;
  final Future<bool> Function(String file) _canOpenVideo;

  Future<ProjectableContent?> call(UnplayableVideo video) async {
    final result = newServiceFileName(_extension);
    final isReady = await _isConverted(video.file, result);
    await _store.delete(video.file);
    if (isReady) {
      return ServiceFile.video(id: newId(), name: video.name, file: result);
    }
    await _store.delete(result);
    return null;
  }

  Future<bool> _isConverted(String file, String result) async {
    try {
      return await _converter.convert(file, into: result) &&
          await _canOpenVideo(result);
    } on Object {
      return false;
    }
  }
}
