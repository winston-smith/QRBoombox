import 'package:flutter_test/flutter_test.dart';
import 'package:qr_jukebox/application/use_cases/remove_custom_directory_use_case.dart';
import 'package:qr_jukebox/domain/entities/media_source.dart';
import 'package:qr_jukebox/domain/repositories/custom_directory_repository.dart';
import 'package:qr_jukebox/domain/repositories/media_source_repository.dart';

class FakeCustomDirectoryRepository implements CustomDirectoryRepository {
  final List<CustomDirectoryMediaSource> directories = [];
  String? removedDirectory;

  @override
  Future<List<CustomDirectoryMediaSource>> getAll() async => directories;

  @override
  Future<void> add(CustomDirectoryMediaSource source) async {
    directories.add(source);
  }

  @override
  Future<void> remove(String directory) async {
    removedDirectory = directory;
    directories.removeWhere((source) => source.directory == directory);
  }
}

class FakeMediaSourceRepository implements MediaSourceRepository {
  MediaSource? activeSource;
  int deactivateCalls = 0;

  @override
  Future<MediaSource?> getActive() async => activeSource;

  @override
  Future<void> activate(MediaSource source) async {
    activeSource = source;
  }

  @override
  Future<void> deactivate() async {
    deactivateCalls++;
    activeSource = null;
  }
}

void main() {
  late FakeCustomDirectoryRepository customDirectoryRepository;
  late FakeMediaSourceRepository mediaSourceRepository;
  late RemoveCustomDirectoryUseCase useCase;

  const directory = '/home/user/Music';

  setUp(() {
    customDirectoryRepository = FakeCustomDirectoryRepository();
    mediaSourceRepository = FakeMediaSourceRepository();

    useCase = RemoveCustomDirectoryUseCase(
      customDirectoryRepository: customDirectoryRepository,
      mediaSourceRepository: mediaSourceRepository,
    );
  });

  test('deactivates an active directory before removing it', () async {
    mediaSourceRepository.activeSource =
        const CustomDirectoryMediaSource(directory: directory);

    await useCase.execute(directory);

    expect(mediaSourceRepository.deactivateCalls, 1);
    expect(mediaSourceRepository.activeSource, isNull);
    expect(customDirectoryRepository.removedDirectory, directory);
  });

  test('does not deactivate a different active directory', () async {
    mediaSourceRepository.activeSource =
        const CustomDirectoryMediaSource(directory: '/home/user/Other');

    await useCase.execute(directory);

    expect(mediaSourceRepository.deactivateCalls, 0);
    expect(mediaSourceRepository.activeSource, isNotNull);
    expect(customDirectoryRepository.removedDirectory, directory);
  });

  test('does not deactivate an active installed pack', () async {
    mediaSourceRepository.activeSource =
        const InstalledPackMediaSource(packId: 'mozart');

    await useCase.execute(directory);

    expect(mediaSourceRepository.deactivateCalls, 0);
    expect(mediaSourceRepository.activeSource, isA<InstalledPackMediaSource>());
    expect(customDirectoryRepository.removedDirectory, directory);
  });

  test('removes an unknown directory without deactivating the source',
      () async {
    await useCase.execute(directory);

    expect(mediaSourceRepository.deactivateCalls, 0);
    expect(customDirectoryRepository.removedDirectory, directory);
  });
}
