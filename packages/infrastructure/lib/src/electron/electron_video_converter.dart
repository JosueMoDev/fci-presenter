import 'package:core/core.dart';
import 'package:infrastructure/src/electron/shell_request.dart';

class ElectronVideoConverter implements VideoConverter {
  const new(this._request);

  final ShellRequest _request;

  @override
  Future<bool> canConvert(String file) async =>
      await _request('videos.canConvert', file) == true;

  @override
  Future<bool> convert(String file, {required String into}) async =>
      await _request('videos.convert', {'name': file, 'into': into}) == true;

  @override
  Future<void> cancel() => _request('videos.cancel');
}
