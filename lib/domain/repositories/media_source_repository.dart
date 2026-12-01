import 'package:qr_boombox/domain/entities/media_source.dart';

abstract interface class MediaSourceRepository {
  Future<MediaSource?> getActive();

  Future<void> activate(MediaSource source);

  Future<void> deactivate();
}
