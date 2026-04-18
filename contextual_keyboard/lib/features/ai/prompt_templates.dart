/// Pre-built prompt templates for AI features.
///
/// Each template uses {input} and {tone} placeholders that get
/// substituted before sending to the Gemini API.
class PromptTemplates {
  PromptTemplates._();

  /// Professional email generator
  static const String emailGenerator = '''
You are a professional assistant.

User input: {input}
Tone: {tone}

Generate a short, clear email.
Max 120 words.
Include subject line, greeting, body, and sign-off.
Do not include any markdown formatting.''';

  /// Tone rewriting
  static const String toneRewrite = '''
Rewrite the text in {tone} tone:

{input}

Keep meaning same, improve clarity.
Return only the rewritten text, no explanations.''';

  /// Tanglish (Tamil in English letters) to proper English
  static const String tanglishToEnglish = '''
Convert Tanglish (Tamil in English letters) into proper English.

Input:
{input}

Steps:
1. Understand the Tamil meaning
2. Convert to fluent English
3. Keep conversational tone

Return only the English translation, no explanations or steps.''';

  /// Smart next-word suggestion based on context
  static const String smartSuggestion = '''
Given this text being typed: "{input}"

Predict the next 3 most likely words the user might type.
Return ONLY the 3 words separated by | character.
Example: word1|word2|word3

Do not include any explanation or extra text.''';

  /// Text autocomplete
  static const String autocomplete = '''
Complete this sentence naturally: "{input}"

Return ONLY the completion (not the original text).
Keep it short (under 15 words).
Make it sound natural and conversational.''';

  /// Build a prompt by substituting placeholders.
  static String build(String template, {String? input, String? tone}) {
    var result = template;
    if (input != null) {
      result = result.replaceAll('{input}', input);
    }
    if (tone != null) {
      result = result.replaceAll('{tone}', tone);
    }
    return result;
  }
}
