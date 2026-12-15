import 'local_storage_stub.dart'
    if (dart.library.io) 'local_storage_io.dart'
    if (dart.library.js_interop) 'local_storage_web.dart';

/// Centralized Storage service contract for managing local persistence (e.g. tokens, preferences).
abstract class StorageService {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);

  Future<void> setBool(String key, bool value);
  Future<bool?> getBool(String key);

  Future<void> remove(String key);
  Future<void> clear();
}

/// Creates a lightweight, platform-appropriate persistent [StorageService].
///
/// Uses local JSON file storage on mobile/desktop (`dart:io`) and browser
/// `localStorage` on Flutter Web (`dart:js_interop`), falling back safely to
/// in-memory storage if platform persistence is unavailable.
StorageService createLocalStorageService() => createPlatformStorageService();

/// In-memory implementation of [StorageService] for tests and ephemeral sessions.
class InMemoryStorageService implements StorageService {
  final Map<String, dynamic> _storage = {};

  @override
  Future<void> setString(String key, String value) async {
    _storage[key] = value;
  }

  @override
  Future<String?> getString(String key) async {
    return _storage[key] as String?;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _storage[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async {
    return _storage[key] as bool?;
  }

  @override
  Future<void> remove(String key) async {
    _storage.remove(key);
  }

  @override
  Future<void> clear() async {
    _storage.clear();
  }
}
