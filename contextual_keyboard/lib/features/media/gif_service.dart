import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import '../../core/utils/cache_manager.dart';

/// GIF search service using Giphy API.
///
/// Features:
/// - Search GIFs by query
/// - Get trending GIFs
/// - Pagination support
/// - Response caching
class GifService {
  final CacheManager<String, List<GifItem>> _cache = CacheManager(maxEntries: 20);

  /// Search for GIFs.
  Future<List<GifItem>> search(String query, {int limit = 20, int offset = 0}) async {
    if (query.trim().isEmpty) return trending(limit: limit);

    final cacheKey = 'search:$query:$offset';
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    if (!AppConfig.hasGiphyKey) return [];

    try {
      final url = Uri.parse(
        '${AppConfig.giphyBaseUrl}/search'
        '?api_key=${AppConfig.giphyApiKey}'
        '&q=${Uri.encodeQueryComponent(query)}'
        '&limit=$limit'
        '&offset=$offset'
        '&rating=pg-13'
        '&lang=en',
      );

      final response = await http.get(url).timeout(
        Duration(seconds: AppConfig.apiTimeoutSeconds),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = _parseResults(data);
        _cache.set(cacheKey, items);
        return items;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  /// Get trending GIFs.
  Future<List<GifItem>> trending({int limit = 20, int offset = 0}) async {
    final cacheKey = 'trending:$offset';
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    if (!AppConfig.hasGiphyKey) return [];

    try {
      final url = Uri.parse(
        '${AppConfig.giphyBaseUrl}/trending'
        '?api_key=${AppConfig.giphyApiKey}'
        '&limit=$limit'
        '&offset=$offset'
        '&rating=pg-13',
      );

      final response = await http.get(url).timeout(
        Duration(seconds: AppConfig.apiTimeoutSeconds),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = _parseResults(data);
        _cache.set(cacheKey, items);
        return items;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  List<GifItem> _parseResults(Map<String, dynamic> data) {
    final results = data['data'] as List? ?? [];
    return results.map((gif) {
      final images = gif['images'] as Map<String, dynamic>? ?? {};

      // Use fixed_height_small for preview (lower memory)
      final preview = images['fixed_height_small'] as Map<String, dynamic>? ?? {};
      // Use fixed_height for full display
      final full = images['fixed_height'] as Map<String, dynamic>? ?? {};

      return GifItem(
        id: gif['id'] as String? ?? '',
        title: gif['title'] as String? ?? '',
        previewUrl: preview['url'] as String? ?? '',
        fullUrl: full['url'] as String? ?? '',
        width: int.tryParse(preview['width']?.toString() ?? '0') ?? 0,
        height: int.tryParse(preview['height']?.toString() ?? '0') ?? 0,
      );
    }).toList();
  }

  void clearCache() => _cache.clear();
}

/// Represents a single GIF result.
class GifItem {
  final String id;
  final String title;
  final String previewUrl;
  final String fullUrl;
  final int width;
  final int height;

  GifItem({
    required this.id,
    required this.title,
    required this.previewUrl,
    required this.fullUrl,
    required this.width,
    required this.height,
  });
}
