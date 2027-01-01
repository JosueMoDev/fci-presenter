import 'package:core/core.dart';
import 'package:display/src/electron/shell.dart';
import 'package:display/src/native_location_access.dart';

class ElectronLocationAccess implements LocationAccess {
  const new(this._shell);

  final Shell _shell;

  @override
  Future<AssetLocation?> choose() async {
    final path = await _shell.request('folders.choose');
    return path is String ? AssetLocation(path: path) : null;
  }

  @override
  Future<AssetLocation?> open(AssetLocation? location) async {
    if (location != null) return location;
    final home = await _shell.request('folders.home');
    return home is String
        ? AssetLocation(path: '$home/${NativeLocationAccess.defaultLocation}')
        : null;
  }

  @override
  Future<bool> reveal(String path) async =>
      await _shell.request('folders.reveal', path) == true;
}
