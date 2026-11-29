import 'package:qr_boombox/domain/entities/installed_pack.dart';

abstract interface class PackInstallService {
  Future<InstalledPack> install({
    required Uri url,
    required String expectedChecksum,
    required String password,
  });
}
