import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../core/config/app_config.dart';
import '../ai/ai_service.dart';

/// Voice-to-text pipeline: Record → Whisper API → Tamil/English text.
///
/// Flow:
/// 1. Record audio from microphone (m4a format for efficiency)
/// 2. Upload to OpenAI Whisper API for transcription
/// 3. Optionally translate Tamil to English via Gemini
/// 4. Return the final text for keyboard insertion
class VoiceService {
  final AudioRecorder _recorder = AudioRecorder();
  final AIService _aiService = AIService();
  String? _recordingPath;
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  /// Start recording audio from the microphone.
  Future<bool> startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        _recordingPath = '${dir.path}/voice_input_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 64000, // Low bitrate for efficiency
            sampleRate: 16000, // Whisper optimal sample rate
          ),
          path: _recordingPath!,
        );

        _isRecording = true;
        return true;
      }
      return false;
    } catch (e) {
      _isRecording = false;
      return false;
    }
  }

  /// Stop recording and return the audio file path.
  Future<String?> stopRecording() async {
    if (!_isRecording) return null;

    try {
      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      _isRecording = false;
      return null;
    }
  }

  /// Transcribe audio file using OpenAI Whisper API.
  /// 
  /// [language] hint for Whisper (e.g., 'ta' for Tamil, 'en' for English).
  Future<String> transcribe({String language = 'en'}) async {
    final audioPath = await stopRecording();
    if (audioPath == null) return 'Recording failed.';

    if (!AppConfig.hasOpenAiKey) {
      return '[OpenAI API key not configured]';
    }

    try {
      final file = File(audioPath);
      if (!await file.exists()) return 'Audio file not found.';

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConfig.openAiBaseUrl}/audio/transcriptions'),
      );

      request.headers['Authorization'] = 'Bearer ${AppConfig.openAiApiKey}';
      request.fields['model'] = 'whisper-1';
      request.fields['language'] = language;
      request.fields['response_format'] = 'json';

      request.files.add(
        await http.MultipartFile.fromPath('file', audioPath),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30), // Audio uploads may take longer
      );

      final response = await http.Response.fromStream(streamedResponse);

      // Clean up the audio file
      try {
        await file.delete();
      } catch (_) {}

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['text'] as String? ?? 'No transcription available.';
      } else {
        return 'Transcription error: ${response.statusCode}';
      }
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        return 'Transcription timed out.';
      }
      return 'Error: ${e.toString().substring(0, 80)}';
    }
  }

  /// Full Tamil voice → English text pipeline.
  /// Records → Whisper (Tamil) → Gemini translation → English output.
  Future<String> tamilVoiceToEnglish() async {
    // Step 1: Transcribe in Tamil
    final tamilText = await transcribe(language: 'ta');

    if (tamilText.startsWith('[') || tamilText.startsWith('Error')) {
      return tamilText; // Propagate error
    }

    // Step 2: Translate using Gemini
    return _aiService.tanglishToEnglish(tamilText);
  }

  /// Dispose resources.
  void dispose() {
    _recorder.dispose();
  }
}
