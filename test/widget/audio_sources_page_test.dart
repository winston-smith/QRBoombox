import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_boombox/application/use_cases/activate_media_source_use_case.dart';
import 'package:qr_boombox/application/use_cases/add_custom_directory_use_case.dart';
import 'package:qr_boombox/application/use_cases/load_audio_sources_use_case.dart';
import 'package:qr_boombox/application/use_cases/remove_custom_directory_use_case.dart';
import 'package:qr_boombox/application/use_cases/remove_installed_pack_use_case.dart';
import 'package:qr_boombox/domain/entities/installed_pack.dart';
import 'package:qr_boombox/domain/entities/media_source.dart';
import 'package:qr_boombox/screens/audio_sources_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late _FakeLoadAudioSourcesUseCase loadAudioSources;
  late _FakeAddCustomDirectoryUseCase addDirectory;
  late _FakeActivateMediaSourceUseCase activateMediaSource;
  late _FakeRemoveCustomDirectoryUseCase removeDirectory;
  late _FakeRemoveInstalledPackUseCase removePack;
  late int pickerCalls;
  late int scanCalls;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    loadAudioSources = _FakeLoadAudioSourcesUseCase();
    addDirectory = _FakeAddCustomDirectoryUseCase();
    activateMediaSource = _FakeActivateMediaSourceUseCase();
    removeDirectory = _FakeRemoveCustomDirectoryUseCase();
    removePack = _FakeRemoveInstalledPackUseCase();
    pickerCalls = 0;
    scanCalls = 0;
  });

  Widget createPage() {
    return MaterialApp(
      home: AudioSourcesPage(
        prefs: prefs,
        loadAudioSources: loadAudioSources,
        activateMediaSource: activateMediaSource,
        addCustomDirectory: addDirectory,
        removeCustomDirectory: removeDirectory,
        removeInstalledPack: removePack,
        onScanAudiopack: () async {
          scanCalls++;
        },
        pickDirectory: () async {
          pickerCalls++;
          return '/music';
        },
      ),
    );
  }

  testWidgets('shows installed packs and custom directories', (tester) async {
    loadAudioSources.sources = AudioSources(
      installedPacks: [
        _pack(id: 'mozart', name: 'Mozart'),
      ],
      customDirectories: [
        const CustomDirectoryMediaSource(directory: '/home/user/music'),
      ],
      activeSource: null,
    );

    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    expect(find.text('Installed Packs'), findsOneWidget);
    expect(find.text('Mozart'), findsOneWidget);
    expect(find.text('mozart'), findsOneWidget);

    expect(find.text('Custom Directories'), findsOneWidget);
    expect(find.text('music'), findsOneWidget);
    expect(find.text('/home/user/music'), findsOneWidget);
  });

  testWidgets('activates audio source and reloads list', (tester) async {
    final pack = _pack(id: 'mozart', name: 'Mozart');

    loadAudioSources.sources = AudioSources(
      installedPacks: [pack],
      customDirectories: [],
      activeSource: null,
    );

    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    expect(find.text('Activate'), findsOneWidget);

    await tester.tap(find.text('Activate'));
    await tester.pumpAndSettle();

    expect(
      activateMediaSource.activatedSource,
      isA<InstalledPackMediaSource>(),
    );
    expect(
      (activateMediaSource.activatedSource as InstalledPackMediaSource).packId,
      'mozart',
    );
    expect(loadAudioSources.calls, 2);
  });

  testWidgets('shows folder structure before picking directory',
      (tester) async {
    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Directory'));
    await tester.pumpAndSettle();

    expect(find.text('Expected folder structure'), findsOneWidget);
    expect(find.text("Don't show this again"), findsOneWidget);
    expect(pickerCalls, 0);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(pickerCalls, 1);
    expect(addDirectory.addedDirectory, '/music');
  });

  testWidgets("Don't show again suppresses the dialog", (tester) async {
    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Directory'));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Don't show this again"));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(prefs.getBool('showFolderStructure'), false);
    expect(pickerCalls, 1);

    await tester.tap(find.text('Add Directory'));
    await tester.pumpAndSettle();

    expect(find.text('Expected folder structure'), findsNothing);
    expect(pickerCalls, 2);
  });

  testWidgets('canceling folder structure does not open picker',
      (tester) async {
    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Directory'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(pickerCalls, 0);
    expect(addDirectory.addedDirectory, isNull);
  });

  testWidgets('canceling directory picker does not add directory',
      (tester) async {
    await prefs.setBool('showFolderStructure', false);

    await tester.pumpWidget(
      MaterialApp(
        home: AudioSourcesPage(
          prefs: prefs,
          loadAudioSources: loadAudioSources,
          activateMediaSource: activateMediaSource,
          addCustomDirectory: addDirectory,
          removeCustomDirectory: removeDirectory,
          removeInstalledPack: removePack,
          onScanAudiopack: () async {},
          pickDirectory: () async => null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Directory'));
    await tester.pumpAndSettle();

    expect(addDirectory.addedDirectory, isNull);
    expect(loadAudioSources.calls, 1);
  });

  testWidgets('scans audiopack and reloads list', (tester) async {
    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan Audiopack Code'));
    await tester.pumpAndSettle();

    expect(scanCalls, 1);
    expect(loadAudioSources.calls, 2);
  });

  testWidgets('removing pack requires confirmation', (tester) async {
    loadAudioSources.sources = AudioSources(
      installedPacks: [
        _pack(id: 'mozart', name: 'Mozart'),
      ],
      customDirectories: [],
      activeSource: null,
    );

    await tester.pumpWidget(createPage());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove pack'));
    await tester.pumpAndSettle();

    expect(find.text('Remove audio pack?'), findsOneWidget);
    expect(removePack.removedPackId, isNull);

    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();

    expect(removePack.removedPackId, isNull);

    await tester.tap(find.byTooltip('Remove pack'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();

    expect(removePack.removedPackId, 'mozart');
    expect(loadAudioSources.calls, 2);
  });
}

InstalledPack _pack({
  required String id,
  required String name,
}) {
  return InstalledPack(
    id: id,
    name: name,
    directory: '/packs/$id',
    sourceUrl: Uri.parse('https://example.com/$id.qrj'),
  );
}

class _FakeLoadAudioSourcesUseCase implements LoadAudioSourcesUseCase {
  int calls = 0;

  AudioSources sources = AudioSources(
    installedPacks: [],
    customDirectories: [],
    activeSource: null,
  );

  @override
  Future<AudioSources> execute() async {
    calls++;
    return sources;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAddCustomDirectoryUseCase implements AddCustomDirectoryUseCase {
  String? addedDirectory;

  @override
  Future<void> execute(String directory) async {
    addedDirectory = directory;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeActivateMediaSourceUseCase implements ActivateMediaSourceUseCase {
  MediaSource? activatedSource;

  @override
  Future<void> execute(MediaSource source) async {
    activatedSource = source;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRemoveCustomDirectoryUseCase
    implements RemoveCustomDirectoryUseCase {
  String? removedDirectory;

  @override
  Future<void> execute(String directory) async {
    removedDirectory = directory;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRemoveInstalledPackUseCase implements RemoveInstalledPackUseCase {
  String? removedPackId;

  @override
  Future<void> execute(String packId) async {
    removedPackId = packId;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
