import 'package:material_ui/material_ui.dart';
import 'package:qr_jukebox/application/use_cases/activate_pack_use_case.dart';
import 'package:qr_jukebox/application/use_cases/process_scanned_url_use_case.dart';
import 'package:qr_jukebox/domain/entities/media_source.dart';
import 'package:qr_jukebox/domain/repositories/installed_pack_repository.dart';
import 'package:qr_jukebox/domain/repositories/media_source_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;

import 'package:qr_jukebox/screens/scanner_page.dart';
import 'package:qr_jukebox/screens/settings_page.dart';
import 'package:qr_jukebox/screens/player_page.dart';

typedef AudioSourcesPageFactory = Widget Function({
  required Future<void> Function() onScanAudiopack,
});

class HomePage extends StatefulWidget {
  final SharedPreferences prefs;
  final ProcessScannedUrlUseCase processScannedUrlUseCase;
  final MediaSourceRepository mediaSourceRepository;
  final InstalledPackRepository installedPackRepository;
  final ActivatePackUseCase activatePackUseCase;
  final AudioSourcesPageFactory createAudioSourcesPage;
  

  const HomePage({
    super.key,
    required this.prefs,
    required this.processScannedUrlUseCase,
    required this.mediaSourceRepository,
    required this.installedPackRepository,
    required this.activatePackUseCase,
    required this.createAudioSourcesPage,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _urlController = TextEditingController();
  String _mediaRoot = '';
  String? _mediaSourceName;

  bool _isInstallingPack = false;

  @override
  void initState() {
    super.initState();
    _loadMediaSource();
  }

  Future<void> _loadMediaSource() async {
    final source = await widget.mediaSourceRepository.getActive();

    String mediaRoot = '';
    String? mediaSourceName;

    switch (source) {
      case CustomDirectoryMediaSource(:final directory):
        mediaRoot = directory;
        mediaSourceName = path.basename(directory);

      case InstalledPackMediaSource(:final packId):
        final pack = await widget.installedPackRepository.getById(packId);

        if (pack != null) {
          mediaRoot = pack.directory;
          mediaSourceName = pack.name;
        }
    }

    if (!mounted) return;

    setState(() {
      _mediaRoot = mediaRoot;
      _mediaSourceName = mediaSourceName;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _startScanner() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScannerPage()),
    );

    if (result == null || !mounted) return;

    await _processUrl(result);
  }

  Future<void> _processUrl(String url) async {
    try {
      final outcome = await widget.processScannedUrlUseCase.execute(
        url,
        onPackInstallationChanged: (isInstalling) {
          if (mounted) {
            setState(() => _isInstallingPack = isInstalling);
          }
        },
      );

      if (!mounted) return;

      _handleScanOutcome(outcome);

      if (outcome is PackActivated) {
        await _loadMediaSource();
      }
    } catch (error) {
      if (!mounted) return;

      _snack('Audiopack konnte nicht installiert werden: $error');
    }
  }

  void _handleScanOutcome(ScanOutcome outcome) {
    switch (outcome) {
      case TrackResolved(:final file, :final parsed):
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlayerPage(
            file: file,
            prefs: widget.prefs,
            processScannedUrlUseCase: widget.processScannedUrlUseCase,
            trackId: parsed.trackId.toString(),
            gameName: parsed.folders.isNotEmpty
                ? parsed.folders.last
                : null,
          ),
          ),
        );

      case PackActivated(:final pack):
        _snack('Audiopack "${pack.name}" aktiviert.');

      case InvalidUrl():
        _snack('Ungültiges URL-Format.');

      case TrackNotFound():
        _snack('Kein passender Audiotrack gefunden.');
    }
  }

  void _showUrlDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter URL'),
        content: TextField(
          controller: _urlController,
          decoration: const InputDecoration(
            labelText: 'URL',
            hintText: 'example.com/de/aaaa0015/00015',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          onSubmitted: (_) => _submitDialog(ctx),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => _submitDialog(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _submitDialog(BuildContext ctx) {
    final url = _urlController.text.trim();
    _urlController.clear();
    Navigator.pop(ctx);

    if (url.isNotEmpty) {
      _processUrl(url);
    }
  }

  Future<void> _scanAudiopack() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScannerPage()),
    );

    if (result == null || !mounted) return;

    await _processUrl(result);
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          prefs: widget.prefs,
          mediaSourceRepository: widget.mediaSourceRepository,
          createAudioSourcesPage: () => widget.createAudioSourcesPage(
            onScanAudiopack: _scanAudiopack,
          ),
        ),
      ),
    );

    if (mounted) {
      await _loadMediaSource();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasRoot = _mediaRoot.isNotEmpty;

    if (_isInstallingPack) {
      return Scaffold(
        appBar: AppBar(title: const Text('Installing pack')),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Downloading and installing pack...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.onPrimaryContainer,
        title: const Text('QR Jukebox'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/branding/app_icon_inapp.png',
                width: 128,
                height: 128,
                color: cs.primary,
              ),
              const SizedBox(height: 4),
              Text(
                'QR Jukebox',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasRoot ? Icons.folder_rounded : Icons.folder_off,
                    size: 16,
                    color: hasRoot ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      hasRoot
                          ? _mediaSourceName ?? path.basename(_mediaRoot)
                          : 'No media source configured',
                      key: const Key('mediaFolderText'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: hasRoot ? Colors.green : Colors.orange,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _startScanner,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan QR Code'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showUrlDialog,
                  icon: const Icon(Icons.edit),
                  label: const Text('Enter URL manually'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              if (!hasRoot) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _openSettings,
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Setup Media Folder'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.orange,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
