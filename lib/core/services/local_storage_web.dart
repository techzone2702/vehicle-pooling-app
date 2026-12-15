import 'dart:js_interop';

import 'storage_service.dart';

@JS('window.localStorage')
external _WebLocalStorage? get _webLocalStorage;

extension type _WebLocalStorage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
  external void removeItem(String key);
}

/// Creates the Flutter Web `localStorage`-backed storage service.
StorageService createPlatformStorageService() => WebLocalStorageService();

/// Browser `localStorage`-backed [StorageService] for Flutter Web.
class WebLocalStorageService implements StorageService {
  static const String _prefix = 'vp_';
  final Map<String, String> _fallback = {};

  String _prefixed(String key) => '$_prefix$key';

  @override
  Future<void> setString(String key, String value) async {
    final storage = _webLocalStorage;
    if (storage != null) {
      storage.setItem(_prefixed(key), value);
    } else {
      _fallback[key] = value;
    }
  }

  @override
  Future<String?> getString(String key) async {
    final storage = _webLocalStorage;
    if (storage != null) {
      return storage.getItem(_prefixed(key));
    }
    return _fallback[key];
  }

  @override
  Future<void> setBool(String key, bool value) async {
    await setString(key, value ? 'true' : 'false');
  }

  @override
  Future<bool?> getBool(String key) async {
    final raw = await getString(key);
    if (raw == 'true') return true;
    if (raw == 'false') return false;
    return null;
  }

  @override
  Future<void> remove(String key) async {
    final storage = _webLocalStorage;
    if (storage != null) {
      storage.removeItem(_prefixed(key));
    } else {
      _fallback.remove(key);
    }
  }

  @override
  Future<void> clear() async {
    _fallback.clear();
  }
}
