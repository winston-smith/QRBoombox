import 'package:flutter_test/flutter_test.dart';

import 'package:qr_boombox/application/use_cases/remove_installed_pack_use_case.dart';
import 'package:qr_boombox/domain/entities/media_source.dart';

import '../../fakes/fake_installed_pack_repository.dart';
import '../../fakes/fake_media_source_repository.dart';

void main() {
  late FakeInstalledPackRepository installedPackRepository;
  late FakeMediaSourceRepository mediaSourceRepository;
  late RemoveInstalledPackUseCase useCase;

  const testPackId = 'testpack';

  setUp(() {
    installedPackRepository = FakeInstalledPackRepository();
    mediaSourceRepository = FakeMediaSourceRepository();

    useCase = RemoveInstalledPackUseCase(
      installedPackRepository: installedPackRepository,
      mediaSourceRepository: mediaSourceRepository,
    );
  });

  test('deactivates an installed pack before removing it', () async {
    mediaSourceRepository.activeSource =
        const InstalledPackMediaSource(packId: testPackId);

    await useCase.execute(testPackId);

    expect(mediaSourceRepository.deactivateCalls, 1);
    expect(mediaSourceRepository.activeSource, isNull);
    expect(await installedPackRepository.getById('testpack'), isNull);
  });

  test('does not deactivate a different active directory', () async {
    mediaSourceRepository.activeSource =
        const CustomDirectoryMediaSource(directory: '/home/user/Other');

    await useCase.execute(testPackId);

    expect(mediaSourceRepository.deactivateCalls, 0);
    expect(mediaSourceRepository.activeSource, isNotNull);
    expect(await installedPackRepository.getById(testPackId), null);
  });

  test('does not deactivate an active installed pack', () async {
    mediaSourceRepository.activeSource =
        const InstalledPackMediaSource(packId: 'mozart');

    await useCase.execute(testPackId);

    expect(mediaSourceRepository.deactivateCalls, 0);
    expect(mediaSourceRepository.activeSource, isA<InstalledPackMediaSource>());
  });

  test('removes an unknown directory without deactivating the source',
      () async {
    await useCase.execute(testPackId);

    expect(mediaSourceRepository.deactivateCalls, 0);
    expect(await installedPackRepository.getById(testPackId), isNull);
  });
}
