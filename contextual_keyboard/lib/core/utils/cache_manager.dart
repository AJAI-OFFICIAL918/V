import 'dart:collection';

/// A lightweight LRU (Least Recently Used) cache for AI/API responses.
///
/// Prevents duplicate API calls for the same input. Entries expire after [ttl].
/// Maximum [maxEntries] items stored; oldest evicted first.
class CacheManager<K, V> {
  final int maxEntries;
  final Duration ttl;
  final LinkedHashMap<K, _CacheEntry<V>> _cache = LinkedHashMap();

  CacheManager({
    this.maxEntries = 50,
    this.ttl = const Duration(minutes: 5),
  });

  /// Retrieve a cached value for [key], or null if expired/missing.
  V? get(K key) {
    final entry = _cache[key];
    if (entry == null) return null;

    if (DateTime.now().difference(entry.timestamp) > ttl) {
      _cache.remove(key);
      return null;
    }

    // Move to end (most recently used)
    _cache.remove(key);
    _cache[key] = entry;
    return entry.value;
  }

  /// Store a value in the cache under [key].
  void set(K key, V value) {
    // Evict oldest if at capacity
    if (_cache.length >= maxEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = _CacheEntry(value: value, timestamp: DateTime.now());
  }

  /// Check if [key] exists and is not expired.
  bool has(K key) => get(key) != null;

  /// Clear the entire cache.
  void clear() => _cache.clear();

  /// Current number of entries.
  int get length => _cache.length;

  /// Remove expired entries.
  void evictExpired() {
    final now = DateTime.now();
    _cache.removeWhere((_, entry) => now.difference(entry.timestamp) > ttl);
  }
}

class _CacheEntry<V> {
  final V value;
  final DateTime timestamp;

  _CacheEntry({required this.value, required this.timestamp});
}
