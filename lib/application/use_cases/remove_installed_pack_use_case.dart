import 'package:qr_jukebox/domain/entities/media_source.dart';
import 'package:qr_jukebox/domain/repositories/installed_pack_repository.dart';
import 'package:qr_jukebox/domain/repositories/media_source_repository.dart';

class RemoveInstalledPackUseCase {
  final InstalledPackRepository installedPackRepository;
  final MediaSourceRepository mediaSourceRepository;

  RemoveInstalledPackUseCase({
    required this.installedPackRepository,
    required this.mediaSourceRepository,
  });

  Future<void> execute(String packId) async {
    final activeSource = await mediaSourceRepository.getActive();

    if (activeSource is InstalledPackMediaSource &&
        activeSource.packId == packId) {
      await mediaSourceRepository.deactivate();
    }

    await installedPackRepository.delete(packId);
  }
}
