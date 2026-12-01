import 'package:qr_boombox/domain/entities/installed_pack.dart';
import 'package:qr_boombox/domain/entities/media_source.dart';
import 'package:qr_boombox/domain/repositories/custom_directory_repository.dart';
import 'package:qr_boombox/domain/repositories/installed_pack_repository.dart';
import 'package:qr_boombox/domain/repositories/media_source_repository.dart';

class AudioSources {
  final List<InstalledPack> installedPacks;
  final List<CustomDirectoryMediaSource> customDirectories;
  final MediaSource? activeSource;

  const AudioSources({
    required this.installedPacks,
    required this.customDirectories,
    required this.activeSource,
  });
}

class LoadAudioSourcesUseCase {
  final InstalledPackRepository installedPackRepository;
  final CustomDirectoryRepository customDirectoryRepository;
  final MediaSourceRepository mediaSourceRepository;

  LoadAudioSourcesUseCase({
    required this.installedPackRepository,
    required this.customDirectoryRepository,
    required this.mediaSourceRepository,
  });

  Future<AudioSources> execute() async {
    final installedPacks = await installedPackRepository.getAll();
    final customDirectories = await customDirectoryRepository.getAll();
    final activeSource = await mediaSourceRepository.getActive();

    return AudioSources(
      installedPacks: installedPacks,
      customDirectories: customDirectories,
      activeSource: activeSource,
    );
  }
}
