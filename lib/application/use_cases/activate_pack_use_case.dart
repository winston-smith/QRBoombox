import 'package:qr_boombox/domain/entities/installed_pack.dart';
import 'package:qr_boombox/domain/entities/media_source.dart';
import 'package:qr_boombox/domain/repositories/installed_pack_repository.dart';
import 'package:qr_boombox/domain/repositories/media_source_repository.dart';
import 'package:qr_boombox/services/pack_install_service.dart';
import 'package:qr_boombox/utils/url_parser.dart';

class ActivatePackUseCase {
  final InstalledPackRepository installedPackRepository;
  final PackInstallService packInstallService;
  final MediaSourceRepository mediaSourceRepository;

  ActivatePackUseCase({
    required this.installedPackRepository,
    required this.packInstallService,
    required this.mediaSourceRepository,
  });

  Future<InstalledPack> execute(ParsedPackUrl pack) async {
    final installedPack = await installedPackRepository.getById(pack.id) ??
        await packInstallService.install(
          url: pack.url,
          expectedChecksum: pack.expectedChecksum,
          password: pack.password,
        );

    await mediaSourceRepository.activate(
      InstalledPackMediaSource(packId: installedPack.id),
    );

    return installedPack;
  }
}
