import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:qr_boombox/infrastructure/audioplayers_audio_playback_service.dart';
import 'package:qr_boombox/infrastructure/default_pack_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'app/qr_boombox_app.dart';
import 'package:qr_boombox/services/app_version.dart';

// ─── Entry Point ───────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  final prefs = await SharedPreferences.getInstance();

  final keepAwake = prefs.getBool('keepAwake') ?? true;
  WakelockPlus.toggle(enable: keepAwake);

  final audioPlaybackService = AudioplayersAudioPlaybackService(
    () => AudioPlayer(),
  );

  await AppVersion.init();

  runApp(QRBoomboxApp(
    prefs: prefs,
    audioPlaybackService: audioPlaybackService,
    packStorage: DefaultPackStorage(),
  ));
}
