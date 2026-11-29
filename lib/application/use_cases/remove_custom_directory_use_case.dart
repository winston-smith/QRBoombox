import 'package:qr_jukebox/domain/entities/media_source.dart';
import 'package:qr_jukebox/domain/repositories/custom_directory_repository.dart';
import 'package:qr_jukebox/domain/repositories/media_source_repository.dart';

class RemoveCustomDirectoryUseCase {
  final CustomDirectoryRepository customDirectoryRepository;
  final MediaSourceRepository mediaSourceRepository;

  RemoveCustomDirectoryUseCase({
    required this.customDirectoryRepository,
    required this.mediaSourceRepository,
  });

  Future<void> execute(String directory) async {
    final activeSource = await mediaSourceRepository.getActive();

    if (activeSource is CustomDirectoryMediaSource &&
        activeSource.directory == directory) {
      await mediaSourceRepository.deactivate();
    }

    await customDirectoryRepository.remove(directory);
  }
}
