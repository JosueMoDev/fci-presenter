import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

typedef PickImages = Future<List<XFile>> Function();

final Provider<LocationAccess> locationAccessProvider = Provider(
  (_) => throw UnimplementedError('LocationAccess'),
);

final Provider<AssetStore> assetStoreProvider = Provider(
  (_) => throw UnimplementedError('AssetStore'),
);

final Provider<PickImages> pickImagesProvider = Provider(
  (_) =>
      () => openFiles(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Imágenes',
            extensions: ['jpg', 'jpeg', 'png'],
            uniformTypeIdentifiers: ['public.jpeg', 'public.png'],
          ),
        ],
        confirmButtonText: 'Agregar',
      ),
);

final FutureProviderFamily<AssetFolderStatus, AssetLocation?>
assetFolderStatusProvider = FutureProvider.autoDispose
    .family<AssetFolderStatus, AssetLocation?>(
      (ref, location) => ref.watch(assetStoreProvider).inspect(location),
    );
