import 'package:qr_boombox/domain/entities/media_source.dart';
import 'package:qr_boombox/domain/repositories/media_source_repository.dart';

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
