/// Application configuration sourced from --dart-define build arguments.
/// 
/// Usage: flutter run --dart-define=GEMINI_API_KEY=xxx --dart-define=OPENAI_API_KEY=xxx --dart-define=GIPHY_API_KEY=xxx
class AppConfig {
  AppConfig._();

  /// Gemini API key for text generation
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// OpenAI API key for Whisper speech-to-text
  static const String openAiApiKey = String.fromEnvironment('OPENAI_API_KEY');

  /// Giphy API key for GIF search
  static const String giphyApiKey = String.fromEnvironment('GIPHY_API_KEY');

  /// Validate that required API keys are present
  static bool get hasGeminiKey => geminiApiKey.isNotEmpty;
  static bool get hasOpenAiKey => openAiApiKey.isNotEmpty;
  static bool get hasGiphyKey => giphyApiKey.isNotEmpty;

  /// API endpoints
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const String giphyBaseUrl = 'https://api.giphy.com/v1/gifs';

  /// Performance constants
  static const int debounceMs = 400;
  static const int apiTimeoutSeconds = 10;
  static const int maxCacheEntries = 50;
  static const int cacheTtlMinutes = 5;
  static const int maxSuggestionWords = 3;
}
