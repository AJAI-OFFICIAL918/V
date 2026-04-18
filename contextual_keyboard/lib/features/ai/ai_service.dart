import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import '../../core/utils/cache_manager.dart';
import 'prompt_templates.dart';

/// AI service that interfaces with Google Gemini API for text generation.
///
/// Features:
/// - Email generation with configurable tone
/// - Tone rewriting
/// - Tanglish → English conversion
/// - Smart next-word suggestions
/// - Response caching to minimize API calls
/// - Timeout handling
class AIService {
  final CacheManager<String, String> _cache = CacheManager(
    maxEntries: AppConfig.maxCacheEntries,
    ttl: Duration(minutes: AppConfig.cacheTtlMinutes),
  );

  /// Generate a professional email from user input.
  Future<String> generateEmail(String input, String tone) async {
    final prompt = PromptTemplates.build(
      PromptTemplates.emailGenerator,
      input: input,
      tone: tone,
    );
    return _callGemini(prompt);
  }

  /// Rewrite text in a specific tone.
  Future<String> rewriteTone(String input, String tone) async {
    final prompt = PromptTemplates.build(
      PromptTemplates.toneRewrite,
      input: input,
      tone: tone,
    );
    return _callGemini(prompt);
  }

  /// Convert Tanglish (Tamil in English letters) to proper English.
  Future<String> tanglishToEnglish(String input) async {
    final prompt = PromptTemplates.build(
      PromptTemplates.tanglishToEnglish,
      input: input,
    );
    return _callGemini(prompt);
  }

  /// Get smart next-word suggestions based on typing context.
  Future<List<String>> getSmartSuggestions(String context) async {
    if (context.trim().isEmpty) return [];

    final prompt = PromptTemplates.build(
      PromptTemplates.smartSuggestion,
      input: context,
    );
    final result = await _callGemini(prompt);

    // Parse "word1|word2|word3" format
    return result
        .split('|')
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .take(3)
        .toList();
  }

  /// Autocomplete partially typed text.
  Future<String> autocomplete(String input) async {
    final prompt = PromptTemplates.build(
      PromptTemplates.autocomplete,
      input: input,
    );
    return _callGemini(prompt);
  }

  /// Core Gemini API call with caching, timeout, and error handling.
  Future<String> _callGemini(String prompt) async {
    // Check cache first
    final cacheKey = prompt.hashCode.toString();
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    if (!AppConfig.hasGeminiKey) {
      return '[API key not configured. Run with --dart-define=GEMINI_API_KEY=your_key]';
    }

    try {
      final url = Uri.parse(
        '${AppConfig.geminiBaseUrl}/models/gemini-2.0-flash:generateContent?key=${AppConfig.geminiApiKey}',
      );

      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 256,
          'topP': 0.9,
        },
      });

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(Duration(seconds: AppConfig.apiTimeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text']
                as String? ??
            'No response generated.';

        // Cache the result
        _cache.set(cacheKey, text);
        return text;
      } else {
        return 'API error: ${response.statusCode}';
      }
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return 'Request timed out. Please try again.';
      }
      return 'Error: ${e.toString().substring(0, 80)}';
    }
  }

  /// Clear the response cache.
  void clearCache() => _cache.clear();
}
