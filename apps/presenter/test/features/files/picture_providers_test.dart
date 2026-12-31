import 'dart:ui';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_pictures.dart';

void main() {
  setUpAll(FakeAssets.prepare);

  test('033 CA-05 the pages are drawn for the largest screen', () async {
    final gateway = FakeDisplayGateway();
    final assets = FakeAssets();
    final container = ProviderContainer(
      overrides: [
        displayGatewayProvider.overrideWithValue(gateway),
        ...FakeBible().overrides,
        ...assets.overrides,
      ],
    );
    addTearDown(container.dispose);
    final page = storedPdf(assets).fragments.first.picture;
    if (page == null) return fail('The page has no picture');
    expect(container.read(pictureSizeProvider), const Size(1280, 720));

    final before = container.read(pictureCacheProvider);
    (await before.load(page, isWanted: () => true))?.dispose();
    gateway.connect([
      hall,
      const Output(id: 'led', name: 'Led', width: 2560, height: 1080),
      const Output(id: 'huge', name: 'Enorme', width: 7680, height: 4320),
    ]);
    await pumpEventQueue();
    expect(container.read(pictureSizeProvider), const Size(3840, 2160));
    expect(container.read(pictureCacheProvider), isNot(before));
  });
}
