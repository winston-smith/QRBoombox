# 🎵 QR Boombox

A lightweight, generic offline audio player that maps QR codes to music files in downloaded audio packs. Perfect for DIY board games, scavenger hunts, or interactive exhibits.

## 🚀 How it works

The app scans a QR code containing a code that maps to a locally stored audio file and automatically starts playing

Supported formats: `.mp3`, `.m4a`, `.wav`, `.flac`, `.ogg`.

## ✨ Features

- **Offline First**: No internet connection required once your music or audio packs are stored on the device.
- **Privacy Focused**: No tracking, no ads, no cloud sync.
- **Metadata**: Displays Title, Artist and Album from ID3 tags.
- **Customizable Playback**: Set a global start offset (e.g., 30s) to skip intros.
- **Game Timer**: Optional stopwatch to track "thinking time" per card.
- **Easy Navigation**: Quick 10s skip buttons and marquee for long titles.
- **Orientation Lock**: Fixed portrait mode for a consistent gaming experience.
- **Easy Setup**: Built-in directory picker for your media library or automatic download of audio packs via QR code.

## 🛠️ Built With

This project is built with [Flutter](https://flutter.dev) and powered by these amazing open-source libraries:

- **[flutter_zxing](https://pub.dev/packages/flutter_zxing)** - High-performance, FOSS QR code scanning using ZXing C++ via FFI (F-Droid compliant).
- **[audioplayers](https://pub.dev/packages/audioplayers)** - Reliable audio playback.
- **[audio_metadata_reader](https://pub.dev/packages/audio_metadata_reader)** - Pure-Dart metadata and album art extraction (F-Droid compliant).
- **[file_picker](https://pub.dev/packages/file_picker)** - Native directory selection.
- **[marquee](https://pub.dev/packages/marquee)** - Smooth scrolling for long titles.
- **[url_launcher](https://pub.dev/packages/url_launcher)** - Opening external links.
- **[path](https://pub.dev/packages/path)** - Cross-platform path manipulation.
- **[permission_handler](https://pub.dev/packages/permission_handler)** - Managing Android storage permissions.
- **[wakelock_plus](https://pub.dev/packages/wakelock_plus)** - Prevents the device from sleeping while playing.
- **[package_info_plus](https://pub.dev/packages/package_info_plus/install)** - To get package version during runtime.

## ⚖️ License

This project is licensed under the **MIT License**.

It is inspired by and forked from Lennard Hanß' <a href="https://f-droid.org/de/packages/com.lennardhanss.qrjukebox/">QR Jukebox</a>.
