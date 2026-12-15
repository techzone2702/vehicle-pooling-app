import 'dart:convert';
import 'dart:io';

import 'storage_service.dart';

/// Creates the `dart:io` persistent storage service.
StorageService createPlatformStorageService() => FileStorageService();

/// Lightweight JSON file-backed [StorageService] for mobile and desktop targets.
///
/// Stores key-value preferences inside the platform's application data
/// directory (or a caller-supplied [directory] for deterministic testing),
/// degrading gracefully to in-memory storage if file I/O is unavailable.
class FileStorageService implements StorageService {
  final Directory? directory;
  final String fileName;

  Map<String, dynamic>? _cache;
  File? _resolvedFile;
  Future<void> _writeQueue = Future<void>.value();

  FileStorageService({
    this.directory,
    this.fileName = 'vehicle_pooling_prefs.json',
  });

  Future<File> _getStorageFile() async {
    if (_resolvedFile != null) return _resolvedFile!;
    final dir = directory ?? _resolveAppDataDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _resolvedFile = File('${dir.path}${Platform.pathSeparator}$fileName');
    return _resolvedFile!;
  }

  static Directory _resolveAppDataDirectory() {
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null && appData.isNotEmpty) {
        return Directory('$appData${Platform.pathSeparator}VehiclePooling');
      }
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        return Directory('$home/Library/Application Support/VehiclePooling');
      }
    } else if (Platform.isLinux) {
      final xdg = Platform.environment['XDG_CONFIG_HOME'];
      final home = Platform.environment['HOME'];
      final base = (xdg != null && xdg.isNotEmpty)
          ? xdg
          : (home != null && home.isNotEmpty ? '$home/.config' : null);
      if (base != null) {
        return Directory('$base/vehicle_pooling');
      }
    }
    return Directory('${Directory.systemTemp.path}${Platform.pathSeparator}vehicle_pooling');
  }

  Future<Map<String, dynamic>> _ensureLoaded() async {
    if (_cache != null) return _cache!;
    try {
      final file = await _getStorageFile();
      if (await file.exists()) {
        final raw = await file.readAsString();
        if (raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            _cache = Map<String, dynamic>.from(decoded);
            return _cache!;
          }
        }
      }
    } catch (_) {
      // Fall back to empty in-memory map if storage cannot be read.
    }
    _cache = <String, dynamic>{};
    return _cache!;
  }

  Future<void> _persist() {
    final snapshot = jsonEncode(_cache ?? <String, dynamic>{});
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _getStorageFile();
        await file.writeAsString(snapshot);
      } catch (_) {
        // Ignore write failures in restricted environments; in-memory cache stays valid.
      }
    });
    return _writeQueue;
  }

  @override
  Future<void> setString(String key, String value) async {
    final map = await _ensureLoaded();
    map[key] = value;
    await _persist();
  }

  @override
  Future<String?> getString(String key) async {
    final map = await _ensureLoaded();
    final value = map[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    final map = await _ensureLoaded();
    map[key] = value;
    await _persist();
  }

  @override
  Future<bool?> getBool(String key) async {
    final map = await _ensureLoaded();
    final value = map[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> remove(String key) async {
    final map = await _ensureLoaded();
    map.remove(key);
    await _persist();
  }

  @override
  Future<void> clear() async {
    _cache = <String, dynamic>{};
    await _persist();
  }
}
