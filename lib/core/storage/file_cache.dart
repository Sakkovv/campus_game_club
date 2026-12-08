import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:path_provider/path_provider.dart';

typedef JsonMap = Map<String, dynamic>;

class CachedPayload {
  const CachedPayload({
    required this.items,
    required this.cachedAt,
  });

  final List<JsonMap> items;
  final DateTime cachedAt;
}

class FileCache {
  FileCache({
    this.fileName = 'games_cache.json',
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  final String fileName;
  final Future<Directory> Function() _directoryProvider;

  Future<File> _resolveFile() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/$fileName');
  }

  Future<void> saveGames(List<JsonMap> rawGames) async {
    final file = await _resolveFile();
    final payload = <String, dynamic>{
      'cachedAt': DateTime.now().toUtc().toIso8601String(),
      'items': rawGames,
    };
    await file.writeAsString(jsonEncode(payload), flush: true);
  }

  Future<CachedPayload?> readGames() async {
    try {
      final file = await _resolveFile();
      if (!await file.exists()) {
        return null;
      }

      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! JsonMap) {
        return null;
      }

      final cachedAtRaw = decoded['cachedAt']?.toString();
      final itemsRaw = decoded['items'];
      if (cachedAtRaw == null || itemsRaw is! List) {
        return null;
      }

      final cachedAt = DateTime.tryParse(cachedAtRaw);
      if (cachedAt == null) {
        return null;
      }

      final items = itemsRaw.whereType<JsonMap>().toList();
      return CachedPayload(items: items, cachedAt: cachedAt.toLocal());
    } catch (error, stackTrace) {
      developer.log(
        'Failed to read games cache file',
        name: 'STORAGE',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> clear() async {
    final file = await _resolveFile();
    if (await file.exists()) {
      await file.delete();
    }
  }
}