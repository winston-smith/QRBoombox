import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_boombox/screens/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_media_source_repository.dart';

void main() {
  group('Settings Page', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    SettingsPage createSettingsPage() {
      return SettingsPage(
        prefs: prefs,
        mediaSourceRepository: FakeMediaSourceRepository(),
        createAudioSourcesPage: () => const Scaffold(
          body: Center(
            child: Text('Audio Sources Test Page'),
          ),
        ),
      );
    }

    group('UI', () {
      testWidgets('displays settings page correctly with empty settings',
          (tester) async {
        await pumpMyWidget(
          tester,
          createSettingsPage(),
          size: const Size(1179, 6000),
        );

        expect(find.byType(AppBar), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Settings'),
          ),
          findsOneWidget,
        );

        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('Device Settings'), findsOneWidget);
        expect(find.byKey(const Key('keepAwakeSwitch')), findsOneWidget);
        expect(find.text('Playback Settings'), findsOneWidget);
        expect(find.byKey(const Key('showStopwatchSwitch')), findsOneWidget);
        expect(
          find.byKey(const Key('playbackOffsetTextField')),
          findsOneWidget,
        );
        expect(find.text('Audio Sources'), findsOneWidget);
        expect(find.byKey(const Key('manageAudioSources')), findsOneWidget);
      });

      testWidgets('displays custom setting correctly', (tester) async {
        await prefs.setBool('keepAwake', true);
        await prefs.setBool('showStopwatch', true);
        await prefs.setInt('playbackStartOffset', 15);

        await pumpMyWidget(
          tester,
          createSettingsPage(),
          size: const Size(1179, 6000),
        );

        final keepAwakeSwitch = tester.widget<SwitchListTile>(
          find.byKey(const Key('keepAwakeSwitch')),
        );
        expect(keepAwakeSwitch.value, true);

        final showStopwatchSwitch = tester.widget<SwitchListTile>(
          find.byKey(const Key('showStopwatchSwitch')),
        );
        expect(showStopwatchSwitch.value, true);

        expect(
          find.byKey(const Key('manageAudioSources')),
          findsOneWidget,
        );

        expect(
          tester
              .widget<TextField>(
                find.byKey(const Key('playbackOffsetTextField')),
              )
              .controller!
              .text,
          '15',
        );
      });
    });

    group('Interactions', () {
      testWidgets('saves keepAwake setting when switch is changed',
          (tester) async {
        await pumpMyWidget(
          tester,
          createSettingsPage(),
          size: const Size(1179, 6000),
        );

        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(const Key('keepAwakeSwitch')),
              )
              .value,
          true,
        );

        await tester.tap(find.byKey(const Key('keepAwakeSwitch')));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(const Key('keepAwakeSwitch')),
              )
              .value,
          false,
        );
        expect(prefs.getBool('keepAwake'), false);
      });

      testWidgets('saves showStopwatch setting when switch is changed',
          (tester) async {
        await pumpMyWidget(
          tester,
          createSettingsPage(),
          size: const Size(1179, 6000),
        );

        await tester.tap(
          find.byKey(const Key('showStopwatchSwitch')),
        );
        await tester.pumpAndSettle();

        expect(prefs.getBool('showStopwatch'), true);
      });

      testWidgets('saves playback offset when value is changed',
          (tester) async {
        await pumpMyWidget(
          tester,
          createSettingsPage(),
          size: const Size(1179, 6000),
        );

        final offsetField = find.byKey(
          const Key('playbackOffsetTextField'),
        );

        await tester.ensureVisible(offsetField);
        await tester.enterText(offsetField, '30');
        await tester.pumpAndSettle();

        expect(prefs.getInt('playbackStartOffset'), 30);
      });

      testWidgets('opens audio sources page when manage button is tapped',
          (tester) async {
        await pumpMyWidget(
          tester,
          createSettingsPage(),
          size: const Size(1179, 6000),
        );

        await tester.tap(find.byKey(const Key('manageAudioSources')));
        await tester.pumpAndSettle();

        expect(find.text('Audio Sources Test Page'), findsOneWidget);
      });
    });
  });
}

Future<void> pumpMyWidget(
  WidgetTester tester,
  Widget myWidget, {
  Size size = const Size(1179, 2556),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3.0;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(MaterialApp(home: myWidget));
}
