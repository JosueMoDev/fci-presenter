import 'package:flutter/services.dart';
import 'package:infrastructure/infrastructure.dart';

class AssetBibleFiles implements BibleFiles {
  const new(this._bundle);

  static const _folder = 'assets/bibles/';

  final AssetBundle _bundle;

  @override
  Future<Set<String>> names() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    return {
      for (final asset in manifest.listAssets())
        if (asset.startsWith(_folder)) asset.substring(_folder.length),
    };
  }

  @override
  Future<Uint8List> read(String name) async =>
      Uint8List.sublistView(await _bundle.load('$_folder$name'));
}
