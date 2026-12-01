import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_boombox/application/use_cases/activate_pack_use_case.dart';
import 'package:qr_boombox/domain/entities/media_source.dart';
import 'package:qr_boombox/screens/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_audio_playback_service.dart';
import '../fakes/fake_installed_pack_repository.dart';
import '../fakes/fake_media_source_repository.dart';
import '../fakes/fake_pack_install_service.dart';

Widget createAudioSourcesPage({
  required Future<void> Function() onScanAudiopack,
}) {
  return const Scaffold(
    body: Center(
      child: Text('Audio Sources Test Page'),
    ),
  );
}

void main() {
  group('Home Page', () {
    late SharedPreferences prefs;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    group('UI', () {
      testWidgets('displays correctly with no active audio source',
          (tester) async {
        final mediaSourceRepository = FakeMediaSourceRepository();
        final installedPackRepository = FakeInstalledPackRepository();
        final packInstallService = FakePackInstallService();

        final activatePackUseCase = ActivatePackUseCase(
          installedPackRepository: installedPackRepository,
          packInstallService: packInstallService,
          mediaSourceRepository: mediaSourceRepository,
        );

        await pumpMyWidget(
          tester,
          HomePage(
            prefs: prefs,
            audioPlaybackService: FakeAudioPlaybackService(),
            mediaSourceRepository: mediaSourceRepository,
            installedPackRepository: installedPackRepository,
            activatePackUseCase: activatePackUseCase,
            createAudioSourcesPage: createAudioSourcesPage,
          ),
        );

        await tester.pumpAndSettle();

        // App bar
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('QR Boombox'),
          ),
          findsOneWidget,
        );

        expect(find.byKey(const Key('settingsButton')), findsOneWidget);
        // No active audio source
        expect(
          find.text('No media source configured'),
          findsOneWidget,
        );

        // Main actions
        expect(find.byKey(const Key('scanQRButton')), findsOneWidget);
        expect(find.byKey(const Key('enterURLButton')), findsOneWidget);
        expect(find.byKey(const Key('mediaFolderSetupButton')), findsOneWidget);
      });

      testWidgets(
        'displays media folder and skips setup button with custom settings',
        (tester) async {
          final mediaSourceRepository = FakeMediaSourceRepository()
            ..activeSource = const CustomDirectoryMediaSource(
              directory: '/foo/bar',
            );

          final installedPackRepository = FakeInstalledPackRepository();

          final packInstallService = FakePackInstallService();

          final activatePackUseCase = ActivatePackUseCase(
            installedPackRepository: installedPackRepository,
            packInstallService: packInstallService,
            mediaSourceRepository: mediaSourceRepository,
          );

          await pumpMyWidget(
            tester,
            HomePage(
              prefs: prefs,
              audioPlaybackService: FakeAudioPlaybackService(),
              mediaSourceRepository: mediaSourceRepository,
              installedPackRepository: installedPackRepository,
              activatePackUseCase: activatePackUseCase,
              createAudioSourcesPage: createAudioSourcesPage,
            ),
          );

          await tester.pumpAndSettle();

          expect(find.text('bar'), findsOneWidget);
          expect(find.byKey(const Key('mediaFolderSetupButton')), findsNothing);
        },
      );
    });

    group('Interactions', () {
      testWidgets('navigates to settings page and returns back home',
          (tester) async {
        final mediaSourceRepository = FakeMediaSourceRepository();
        final installedPackRepository = FakeInstalledPackRepository();
        final packInstallService = FakePackInstallService();

        final activatePackUseCase = ActivatePackUseCase(
          installedPackRepository: installedPackRepository,
          packInstallService: packInstallService,
          mediaSourceRepository: mediaSourceRepository,
        );

        await pumpMyWidget(
          tester,
          HomePage(
            prefs: prefs,
            audioPlaybackService: FakeAudioPlaybackService(),
            mediaSourceRepository: mediaSourceRepository,
            installedPackRepository: installedPackRepository,
            activatePackUseCase: activatePackUseCase,
            createAudioSourcesPage: createAudioSourcesPage,
          ),
        );

        await tester.pumpAndSettle();

        // Navigate to settings
        await tester.tap(find.byKey(const Key('settingsButton')));
        await tester.pumpAndSettle();

        final appBarSettings = find.byType(AppBar);
        expect(
          find.descendant(
            of: appBarSettings,
            matching: find.text('Settings'),
          ),
          findsOneWidget,
        );

        // Navigate back home
        await tester.pageBack();
        await tester.pumpAndSettle();

        final appBarHome = find.byType(AppBar);
        expect(
          find.descendant(
            of: appBarHome,
            matching: find.text('QR Boombox'),
          ),
          findsOneWidget,
        );
      });
    });
  });
}

Future<void> pumpMyWidget(WidgetTester tester, Widget myWidget) async {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3.0;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(MaterialApp(home: myWidget));
}
