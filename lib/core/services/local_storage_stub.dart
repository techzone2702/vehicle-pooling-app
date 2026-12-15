import 'storage_service.dart';

/// Fallback stub returning an in-memory [StorageService].
StorageService createPlatformStorageService() => InMemoryStorageService();
