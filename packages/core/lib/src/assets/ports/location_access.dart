import 'package:core/src/assets/domain/asset_location.dart';

abstract interface class LocationAccess {
  Future<AssetLocation?> choose();

  Future<AssetLocation?> open(AssetLocation? location);

  Future<bool> reveal(String path);
}
